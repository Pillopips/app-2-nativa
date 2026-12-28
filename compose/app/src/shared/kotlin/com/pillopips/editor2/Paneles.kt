package com.pillopips.editor2

import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import kotlin.random.Random

@Composable fun Gira() { val a by rememberInfiniteTransition().animateFloat(0f, 360f, infiniteRepeatable(tween(900, easing = LinearEasing))); Canvas(Modifier.size(34.dp)) { drawArc(Color.White, a, 270f, false, style = Stroke(3.dp.toPx(), cap = StrokeCap.Round)) } }

@Composable fun PanelFoco(m: Modelo, f: Foco, marca: Int, no: () -> Unit, si: () -> Unit) = Column(Modifier.fillMaxWidth()) {
    var idx by remember(f) { mutableStateOf(0) }
    Column(Modifier.fillMaxWidth().heightIn(max = 340.dp).verticalScroll(rememberScrollState()).padding(horizontal = 22.dp).padding(top = 8.dp)) {
        when (f.tipo) { "strength" -> Intensidad(m); "hsl" -> Hsl(m, idx) { idx = it }; "split" -> Dividido(m, idx) { idx = it }; "grain" -> PanelGrano(m); "borders" -> Bordes(m); "crop" -> Recorte(m); "curves" -> Curvas(m, idx) { idx = it }
            "capa" -> PanelCapa(m, f.capa ?: "") { f.capa?.let { m.pon(m.edicion.sinCapa(it)) }; si() }; "double" -> PanelDoble(m, idx) { idx = it }; "brush" -> PanelPincel(m, marca)
            "luna" -> ControlLuna(m, true) { mueve -> val e = m.edicion
                fun n(x: Float): String { return if (kotlin.math.abs(x) < 0.05f) "0" else "%.1f".format(java.util.Locale.ROOT, kotlin.math.abs(x)).replace('.', ',') }
                fun d(x: Float): Float { return Math.round(x * 10) / 10f }
                Column { Deslizador("Intensidad", e.valorLuna, 0f, 12f, LUNA, n(e.valorLuna), null, { m.fija() }) { m.cambia(m.edicion.copy(luna = d(it))) }
                    Deslizador("Resplandor", e.lunaLuz, 0f, 12f, 0f, n(e.lunaLuz), null, { m.fija() }) { m.cambia(m.edicion.copy(lunaLuz = d(it))) }
                    Deslizador("Tamaño", e.lunaTam, -6f, 6f, 0f, (if (e.lunaTam > 0.05f) "+" else if (e.lunaTam < -0.05f) "−" else "") + n(e.lunaTam), null, { m.fija() }) { mueve(); m.cambia(m.edicion.copy(lunaTam = d(it))) } } }
            else -> Sueltos(m, f) }
    }
    val e = m.edicion; val on = when (f.tipo) { "strength" -> e.fuerza != 1f || e.caracter != 0f || e.calidez != 0f || e.fxBlur != 1f || e.fxPal != 0 || e.fxGrain != 1f || e.fxSharp != Datos.nitido(e.filtro) || e.fxSil != 0f; "crop" -> !e.geo.recta; "curves" -> e.curvas.any { it != RECTA }; "luna" -> e.conLuna; "capa" -> false; "double" -> e.tomas.isNotEmpty(); "brush" -> m.hayTrazos; else -> e.tocado(f.ids) }
    Row(Modifier.fillMaxWidth().height(60.dp).padding(horizontal = 6.dp), Arrangement.SpaceBetween, Alignment.CenterVertically) {
        Boton("i-x", 26.dp, caja = 52.dp, f = no)
        // tocar el nombre restablece la herramienta
        Row(Modifier.height(36.dp).clip(CircleShape).background(C.alto2).toca { if (f.tipo == "luna") m.restableceLuna() else if (f.tipo == "brush") m.borraTrazos() else if (f.tipo != "capa") m.pon(when (f.tipo) { "strength" -> e.conFiltro(e.filtro); "crop" -> e.copy(geo = Geo()); "curves" -> e.copy(curvas = List(4) { RECTA }); "double" -> e.copy(capas = e.capas.map { if (it.esToma) it.copy(s = 0f, giro = 0f, x = 0f, y = 0f, bn = false) else it }).conModo(15); else -> e.sin(f.ids) }) }.padding(horizontal = 16.dp), Arrangement.spacedBy(8.dp), Alignment.CenterVertically) { if (on) Icono("i-reset", 15.dp, C.texto, 2f); Texto(f.titulo, 14f, peso = FontWeight.SemiBold) }
        Boton("i-check", 26.dp, caja = 52.dp, f = si)
    }
}

@Composable private fun ColumnScope.Intensidad(m: Modelo) {
    val e = m.edicion; val id = e.filtro ?: return; val sub = remember(id) { Motor.subajustes(id) }; val fx = id.startsWith("fx:")
        fun d(x: Float) = Math.round(x * 10) / 10f
        val fija = { m.fija() }
    Deslizador("Intensidad", e.fuerza * 12, 0f, 12f, 12f, "%.1f".format(java.util.Locale.ROOT, e.fuerza * 12).replace('.', ','), null, fija) { m.cambia(m.edicion.copy(fuerza = d(it) / 12f)) }
    fun s(x: Float) = if (x == 0f) "0" else "%+.1f".format(java.util.Locale.ROOT, x).replace('.', ',')
    if (sub > 0) Deslizador("Carácter", e.caracter, -6f, 6f, 0f, s(e.caracter), null, fija) { m.cambia(m.edicion.copy(caracter = d(it))) }
    if (sub > 1) Deslizador("Calidez", e.calidez, -6f, 6f, 0f, s(e.calidez), null, fija) { m.cambia(m.edicion.copy(calidez = d(it))) }
    if (fx) {
        Deslizador("Desenfoque", e.fxBlur * 100, 0f, if (id.startsWith("fx:dream2")) 200f else 100f, 100f, "${Math.round(e.fxBlur * 100)}", null, fija) { m.cambia(m.edicion.copy(fxBlur = Math.round(it) / 100f)) }
        Deslizador("Ruido", e.fxGrain * 100, 0f, 200f, 100f, "${Math.round(e.fxGrain * 100)}", null, fija) { m.cambia(m.edicion.copy(fxGrain = Math.round(it) / 100f)) }
        Datos.paletas(id)?.let { ps -> FilaLarga(Modifier.fillMaxWidth().padding(vertical = 6.dp), 10.dp) { ps.forEachIndexed { k, (n, c) -> val on = e.fxPal == k; Column(Modifier.widthIn(min = 54.dp), horizontalAlignment = Alignment.CenterHorizontally) { Punto(on, 30.dp, Brush.verticalGradient(c.map { hex(it) })) { m.pon(e.copy(fxPal = k)) }; Texto(n, 11f, if (on) Color.White else C.apagado, if (on) FontWeight.SemiBold else FontWeight.Normal) } } } }
        Deslizador("Sujeto nítido", e.fxSharp * 100, 0f, 100f, Datos.nitido(id) * 100, "${Math.round(e.fxSharp * 100)}", null, fija) { m.cambia(m.edicion.copy(fxSharp = Math.round(it) / 100f)) }
        if (!id.startsWith("fx:impreso")) Deslizador("Silueta", e.fxSil * 100, 0f, 100f, 0f, "${Math.round(e.fxSil * 100)}", null, fija) { m.cambia(m.edicion.copy(fxSil = Math.round(it) / 100f)) }
    }
}
/** Los colores de las barras de tono, saturación y luminosidad de una banda. */
fun coloresHsl(k: Int): List<List<Color>> {
    val c = Datos.bandas[k].second; val mx = maxOf(c.red, c.green, c.blue); val d = mx - minOf(c.red, c.green, c.blue); val h = if (d < 1e-6f) 0f else ((if (mx == c.red) (c.green - c.blue) / d else if (mx == c.green) (c.blue - c.red) / d + 2 else (c.red - c.green) / d + 4) * 60 + 360) % 360
    return listOf(listOf(Color.hsv((h + 328) % 360, 0.8f, 0.95f), c, Color.hsv((h + 32) % 360, 0.8f, 0.95f)), listOf(Color(0xff8c8c8c), c), listOf(Color.hsv(h, 0.9f, 0.22f), c, Color.hsv(h, 0.25f, 1f)))
}
@Composable private fun ColumnScope.Hsl(m: Modelo, k: Int, sel: (Int) -> Unit) {
    val c = coloresHsl(k); DeAjuste(m, "hslH$k", "H", c[0]); DeAjuste(m, "hslS$k", "S", c[1]); DeAjuste(m, "hslL$k", "L", c[2])
    Row(Modifier.fillMaxWidth().padding(vertical = 4.dp), Arrangement.SpaceBetween) { Datos.bandas.forEachIndexed { j, b -> Column(horizontalAlignment = Alignment.CenterHorizontally) { Punto(j == k, 26.dp, SolidColor(b.second)) { sel(j) }; Box(Modifier.padding(top = 3.dp).size(4.dp).clip(CircleShape).background(if (m.edicion.tocado(listOf("hslH$j", "hslS$j", "hslL$j"))) Color.White else Color.Transparent)) } } }
}
val coloresDivididos = listOf("#e5484d" to 0f, "#f5873b" to 28f, "#f2c94c" to 50f, "#7cc46b" to 100f, "#3cc4c4" to 180f, "#4a7de8" to 220f, "#8e5ae0" to 270f, "#d94fb0" to 320f)
@Composable private fun ColumnScope.Dividido(m: Modelo, k: Int, sel: (Int) -> Unit) {
    val z = listOf("sh", "mid", "hi")[k]; val e = m.edicion; val sat = e.ve("${z}Sat"); val hue = e.ve("${z}Hue")
    Pestanas(listOf("0" to "Sombras", "1" to "Medios", "2" to "Luces"), "$k", Modifier.align(Alignment.CenterHorizontally)) { sel(it.toInt()) }
    Row(Modifier.fillMaxWidth(), Arrangement.SpaceBetween, Alignment.CenterVertically) { Box(Modifier.size(38.dp).toca { m.pon(e.con("${z}Sat", 0f)) }, Alignment.Center) { Icono("i-clear", 24.dp, C.apagado) }
        coloresDivididos.forEach { (c, h) -> val dh = ((hue - h + 540) % 360) - 180; Punto(sat >= 0.005f && kotlin.math.abs(dh) < 6, 24.dp, SolidColor(hex(c))) { m.pon(e.con("${z}Hue", h).let { if (it.ve("${z}Sat") < 0.005f) it.con("${z}Sat", 0.5f) else it }) } } }
    DeAjuste(m, "${z}Sat", "Intensidad"); DeAjuste(m, "${z}Hue", "Tono")
}
@Composable private fun Mas(t: String, on: Boolean, f: () -> Unit) = Row(Modifier.fillMaxWidth().height(36.dp).toca(f = f), Arrangement.spacedBy(6.dp), Alignment.CenterVertically) { Texto(t, 13f, C.suave, FontWeight.SemiBold); Icono(if (on) "i-up" else "i-down", 14.dp, C.suave, 2f) }
@Composable private fun ColumnScope.PanelGrano(m: Modelo) {
    var fino by remember { mutableStateOf(false) }; DeAjuste(m, "grain", "Intensidad"); DeAjuste(m, "grainSize", "Tamaño"); DeAjuste(m, "grainColor", "Color")
    FilaLarga(Modifier.fillMaxWidth().padding(vertical = 4.dp)) { Datos.granos.forEach { g -> Pastilla(g.nombre, g.p.all { (k, x) -> kotlin.math.abs(m.edicion.ve(k) - x) < 0.006f }) { m.pon(m.edicion.copy(fGrain = 0f).con(g.p)) } } }
    Mas("Ajustes avanzados", fino) { fino = !fino }; if (fino) { DeAjuste(m, "grainRough", "Nitidez"); Datos.ajustes.filter { it.grupo == "Grano avanzado" }.forEach { DeAjuste(m, it.id, it.nombre) } }
}
@Composable private fun Semilla(m: Modelo, id: String, t: String) = Row(Modifier.fillMaxWidth().height(46.dp), Arrangement.spacedBy(8.dp), Alignment.CenterVertically) {
    val x = m.edicion.ve(id); Texto(t, 12.5f, C.apagado, m = Modifier.weight(1f)); Boton("i-minus", 20.dp) { m.pon(m.edicion.con(id, (x - 1).coerceAtLeast(0f))) }; Texto("${Math.round(x)}", 15f, peso = FontWeight.SemiBold, m = Modifier.width(46.dp), centro = true); Boton("i-plus", 20.dp) { m.pon(m.edicion.con(id, (x + 1).coerceAtMost(9999f))) }; Boton("i-dice", 22.dp) { m.pon(m.edicion.con(id, Random.nextInt(1, 10000).toFloat())) }
}
val coloresMarco = listOf(floatArrayOf(40f, 0f, 1f), floatArrayOf(40f, 0f, 0f), floatArrayOf(40f, 0f, 0.8f), floatArrayOf(40f, 0f, 0.5f), floatArrayOf(45f, 0.3f, 0.94f), floatArrayOf(46f, 0.9f, 0.6f), floatArrayOf(26f, 0.9f, 0.55f))
fun colorMarco(e: Edicion, c: FloatArray) = kotlin.math.abs(e.ve("frHue") - c[0]) < 0.6f && kotlin.math.abs(e.ve("frSat") - c[1]) < 0.006f && kotlin.math.abs(e.ve("frLum") - c[2]) < 0.006f
/** Pone un marco; si el color era el suyo de siempre, cambia al que le va a este. */
fun conMarco(e: Edicion, k: Int): Edicion { val st = Math.round(e.ve("frStyle")); var n = e; if (st == 0 || colorMarco(e, Datos.sugeridos[st])) n = n.con(mapOf("frHue" to Datos.sugeridos[k][0], "frSat" to Datos.sugeridos[k][1], "frLum" to Datos.sugeridos[k][2])); if (k >= 6) n = n.con("frSeed", Random.nextInt(1, 10000).toFloat()); return n.con("frStyle", k.toFloat()) }
@Composable private fun ColumnScope.Bordes(m: Modelo) {
    val e = m.edicion; val st = Math.round(e.ve("frStyle")); var mas by remember { mutableStateOf(false) }; var color by remember { mutableStateOf(false) }; fun es(c: FloatArray) = colorMarco(e, c)
    DeAjuste(m, "frThick", "Grosor")
    Row(Modifier.fillMaxWidth(), Arrangement.SpaceBetween, Alignment.CenterVertically) { Boton("i-plus", 22.dp, caja = 40.dp, color = if (color) Color.White else C.suave) { color = !color }; coloresMarco.forEach { c -> Punto(es(c), 28.dp, SolidColor(Color.hsl(c[0], c[1], c[2])), true) { m.pon(e.con(mapOf("frHue" to c[0], "frSat" to c[1], "frLum" to c[2], "frStyle" to maxOf(1f, e.ve("frStyle"))))) } } }
    if (color) { DeAjuste(m, "frHue", "Tono"); DeAjuste(m, "frSat", "Intensidad"); DeAjuste(m, "frLum", "Brillo") }
    FilaLarga(Modifier.fillMaxWidth().padding(vertical = 6.dp)) { listOf(1, 2, 4, 6, 7, 8, 9).forEach { k -> Pastilla(Datos.marcos[k], st == k) { m.pon(conMarco(e, k)) } } }
    FilaLarga(Modifier.fillMaxWidth()) { listOf("Mantener formato", "Bordes iguales", "Cuadrado").forEachIndexed { k, n -> Pastilla(n, Math.round(e.ve("frFit")) == k) { m.pon(e.con("frFit", k.toFloat())) } } }
    if (st >= 6) Semilla(m, "frSeed", "Variante"); Mas("Más ajustes", mas) { mas = !mas }; if (mas) { DeAjuste(m, "frRound", "Esquinas"); DeAjuste(m, "frShadow", "Sombra"); if (st >= 6) DeAjuste(m, "frRough", "Irregularidad") }
}
@Composable private fun ColumnScope.Recorte(m: Modelo) {
    val g = m.edicion.geo; val g2 = "%.1f°".format(java.util.Locale.ROOT, g.angulo).replace('.', ',')
    Deslizador("Enderezar", g.angulo, -45f, 45f, 0f, g2, null, { m.fija() }) { a -> m.cambia(m.edicion.copy(geo = m.edicion.geo.copy(angulo = Math.round(a * 10) / 10f, w = 0f, h = 0f, ox = 0f, oy = 0f))) }
    FilaLarga(Modifier.fillMaxWidth().padding(vertical = 6.dp)) { listOf("free" to "Libre", "orig" to "Original", "1:1" to "1:1", "4:5" to "4:5", "3:4" to "3:4", "2:3" to "2:3", "3:2" to "3:2", "16:9" to "16:9", "9:16" to "9:16").forEach { (k, n) -> Pastilla(n, g.aspecto == k) { m.pon(m.edicion.copy(geo = g.copy(aspecto = k, w = 0f, h = 0f, ox = 0f, oy = 0f))) } } }
    Row(Modifier.align(Alignment.CenterHorizontally), Arrangement.spacedBy(26.dp)) {
        fun p(n: Geo) = m.pon(m.edicion.copy(geo = n.copy(w = 0f, h = 0f, ox = 0f, oy = 0f)))
        Boton("i-rotl") { p(g.copy(cuarto = (g.cuarto + 3) % 4)) }; Boton("i-rotr") { p(g.copy(cuarto = (g.cuarto + 1) % 4)) }; Boton("i-flip") { p(g.copy(espejo = !g.espejo)) } }
}
fun opcionDe(e: Edicion, o: Opciones): Int { val x = Math.round(e.ve(o.id)); return if (o.cero > 0) (if (x < 1) o.cero else x) - 1 else x }
fun conOpcion(e: Edicion, o: Opciones, i: Int): Edicion { val n = e.con(o.id, (if (o.cero > 0) i + 1 else i).toFloat()); return if (o.id == "dzGrainMode" && i < 4) n.con("dzGrainSize", listOf(0.6f, 1f, 1.25f, 1f)[i]) else n }
@Composable private fun ColumnScope.Sueltos(m: Modelo, f: Foco) {
    val p = f.pieza; if (p == null) f.ids.forEach { DeAjuste(m, it, if (f.ids.size > 1) Datos.porId.getValue(it).nombre else null) } else {
        p.items.forEach { DeAjuste(m, it.id, if (p.items.size > 1) it.nombre else null) }
        p.opciones?.let { o -> val k = opcionDe(m.edicion, o)
            FilaLarga(Modifier.fillMaxWidth().padding(vertical = 6.dp)) { o.nombres.forEachIndexed { i, n -> Pastilla(n, i == k) { m.pon(conOpcion(m.edicion, o, i)) } } } }
        p.semilla?.let { Semilla(m, it, "Semilla") }
    }
}
val coloresCurva = listOf(Color.White, Color(0xffff6b6b), Color(0xff6bd48a), Color(0xff6ba0ff))
@Composable private fun ColumnScope.Curvas(m: Modelo, k: Int, sel: (Int) -> Unit) {
    Pestanas(listOf("0" to "RGB", "1" to "Rojo", "2" to "Verde", "3" to "Azul"), "$k", Modifier.align(Alignment.CenterHorizontally)) { sel(it.toInt()) }
    CuadroCurva(m, k, Modifier.align(Alignment.CenterHorizontally).padding(vertical = 8.dp).size(230.dp))
}
/** Curva: tocar pone un punto, arrastrarlo lo mueve y sacarlo del cuadro lo quita. */
@Composable fun CuadroCurva(m: Modelo, k: Int, mod: Modifier) {
    val col = coloresCurva[k]
    Canvas(mod.clip(RoundedCornerShape(6.dp)).background(C.alto).pointerInput(k) { awaitEachGesture {
        val d = awaitFirstDown(); val w = size.width.toFloat(); val h = size.height.toFloat()
        fun p(o: Offset) = (o.x / w).coerceIn(0f, 1f) to (1 - o.y / h).coerceIn(0f, 1f)
        var l = m.edicion.curvas[k].sortedBy { it.first }; val (x, y) = p(d.position)
        var i = l.indices.minByOrNull { kotlin.math.hypot(l[it].first - x, l[it].second - y) }!!; if (kotlin.math.hypot(l[i].first - x, l[i].second - y) > 0.1f) { l = (l + (x to y)).sortedBy { it.first }; i = l.indexOf(x to y) }; fun pon(n: Puntos) = m.cambia(m.edicion.copy(curvas = m.edicion.curvas.toMutableList().also { it[k] = n }))
        pon(l); d.consume(); val base = l
        while (true) { val c = awaitPointerEvent().changes.firstOrNull { it.id == d.id } ?: break; if (!c.pressed) { m.fija(); break }; c.consume(); val ex = i == 0 || i == base.size - 1; val (nx, ny) = p(c.position); val fuera = c.position.y < -h * 0.15f || c.position.y > h * 1.15f
            pon(if (fuera && !ex) base.filterIndexed { j, _ -> j != i } else base.toMutableList().also { it[i] = (if (i == 0) nx.coerceAtMost(base[1].first - 0.02f) else if (i == base.size - 1) nx.coerceAtLeast(base[i - 1].first + 0.02f) else nx.coerceIn(base[i - 1].first + 0.02f, base[i + 1].first - 0.02f)) to ny }) }
    } }) {
        val w = size.width; val h = size.height; for (i in 1..3) { drawLine(C.alto3, Offset(w * i / 4, 0f), Offset(w * i / 4, h)); drawLine(C.alto3, Offset(0f, h * i / 4), Offset(w, h * i / 4)) }
        val l = m.edicion.curvas[k].sortedBy { it.first }; val f = curva(l); val p = Path(); for (i in 0..100) { val x = i / 100f; val y = (1 - f(x).coerceIn(0f, 1f)) * h; if (i == 0) p.moveTo(0f, y) else p.lineTo(x * w, y) }; drawPath(p, col, style = Stroke(2.dp.toPx())); l.forEach { drawCircle(col, 5.dp.toPx(), Offset(it.first * w, (1 - it.second) * h)) }
    }
}
private fun curva(p: Puntos): (Float) -> Float {
    val n = p.size; val d = FloatArray(n - 1) { (p[it + 1].second - p[it].second) / maxOf(1e-6f, p[it + 1].first - p[it].first) }; val m = FloatArray(n); m[0] = d[0]; m[n - 1] = d[n - 2]; for (i in 1 until n - 1) m[i] = if (d[i - 1] * d[i] <= 0) 0f else (d[i - 1] + d[i]) / 2
    for (i in 0 until n - 1) { if (kotlin.math.abs(d[i]) < 1e-9f) { m[i] = 0f; m[i + 1] = 0f; continue }; val a = m[i] / d[i]; val b = m[i + 1] / d[i]; val q = a * a + b * b; if (q > 9) { val t = 3 / kotlin.math.sqrt(q); m[i] = t * a * d[i]; m[i + 1] = t * b * d[i] } }
    return { x -> if (x <= p[0].first) p[0].second else if (x >= p[n - 1].first) p[n - 1].second else { var i = 0; while (x > p[i + 1].first) i++; val h = p[i + 1].first - p[i].first; val t = (x - p[i].first) / h; val t2 = t * t; val t3 = t2 * t; (2 * t3 - 3 * t2 + 1) * p[i].second + (t3 - 2 * t2 + t) * h * m[i] + (-2 * t3 + 3 * t2) * p[i + 1].second + (t3 - t2) * h * m[i + 1] } }
}

/** Mide el motor en este aparato: lo que tarda la vista previa y la exportación. */
object Medida {
    var texto by mutableStateOf("")
    fun empieza(m: Modelo) { texto = ""; m.tarea { s -> texto = runCatching { mide(s, m.ancho, m.alto) }.getOrElse { "Ha fallado: ${it.message}" } } }
    /** Desde el Estudio: abre la foto solo para medir. */
    fun empieza(f: FotoGuardada) { texto = ""; kotlin.concurrent.thread(name = "medida") { texto = runCatching { val s = Estudio.sesion(f, Sistema.ladoVista); try { val m = Motor.medidas(s); mide(s, m[0].toInt(), m[1].toInt()) } finally { Motor.cierra(s) } }.getOrElse { "Ha fallado: ${it.message}" } } }
    /** Para las pruebas automáticas (sin tarjeta gráfica): colores y una vista previa. */
    fun corta(s: Long, w: Int, h: Int): String { val b = java.nio.ByteBuffer.allocateDirect(64 shl 20); val o = StringBuilder("Editor 2 ${Sistema.version} · ${Sistema.aparato}\n${Motor.nombre()}\nFoto $w × $h\n${Motor.comprueba()}\n"); val t0 = System.nanoTime(); Motor.vista(s, Edicion(filtro = "Agfa AU1").json(), false, 0, b); o.append("Vista con filtro: ${(System.nanoTime() - t0) / 1_000_000} ms\n${Motor.desglose(s, Edicion(filtro = "Agfa AU1").json())}\nExportar: ${Motor.exporta(s, Edicion(filtro = "Agfa AU1").json(), false, 95).size / 1024} KB\n"); return o.toString().also { println("EDITOR2-MEDIDA\n$it\nEDITOR2-FIN") } }
    fun mide(s: Long, w: Int, h: Int): String {
        val b = java.nio.ByteBuffer.allocateDirect(64 shl 20); val o = StringBuilder("Editor 2 ${Sistema.version} · ${Sistema.aparato}\n${Motor.nombre()}\nFoto $w × $h · vista ${Sistema.ladoVista}\n${Motor.comprueba()}\n\n")
        fun t(f: () -> Unit): Long { val t0 = System.nanoTime(); f(); return (System.nanoTime() - t0) / 1_000_000 }
        listOf("Sin ajustes" to Edicion(), "Filtro AU1" to Edicion(filtro = "Agfa AU1"), "Filtro + ajustes + grano" to Edicion(filtro = "Agfa AU1").con(mapOf("exposure" to 0.2f, "contrast" to 0.2f, "clarity" to 0.3f, "grain" to 0.4f)), "Dream" to Edicion(filtro = "fx:dream"), "Dream 2" to Edicion(filtro = "fx:dream2"), "Impreso 70 (la primera vez busca a la persona)" to Edicion(filtro = "fx:impreso"), "Impreso arcoíris" to Edicion().conFiltro("fx:impreso-arcoiris"), "Filtro y dos capas" to Edicion(filtro = "Agfa AU1", capas = listOf(Capa.filtro().copy(look = "P5 (VSCO)"), Capa.fuga())))
            .forEach { (n, e) -> val a = t { Motor.vista(s, e.json(), false, 0, b) }
                // cada vista cambia algo: si no, el motor aprovecha la de antes y no se mide nada
                fun media(rapida: Int, f: (Int) -> Edicion) = (0 until 8).map { i -> val j = f(i).json(); t { Motor.vista(s, j, false, rapida, b) } }.sorted()[4]
                val luz = { i: Int -> e.con("exposure", e.ve("exposure") + 0.01f * (i + 1)) }; val r = media(0, luz); val m = media(1, luz); o.append("$n: $r ms (la primera vez, $a ms; moviendo un control, $m ms")
                if (m > 60) o.append(" o, más pequeña, ${media(2, luz)} ms"); if (e.filtro?.startsWith("fx:") == true) o.append("; moviendo Intensidad o Ruido, ${media(0) { i -> e.copy(fuerza = 0.98f - 0.02f * i) }} ms"); o.append(")\n") }
        run { Motor.vista(s, Edicion().json(), false, 0, b); var w0 = 0; var h0 = 0; Motor.vista(s, Edicion().json(), false, 0, b).let { w0 = (it shr 32).toInt(); h0 = (it and 0xffffffffL).toInt() }; val q = (0 until 8).map { t { Sistema.imagen(b, w0, h0) } }.sorted()[4]; o.append("\n${Motor.desglose(s, Edicion().json())}\nPasarla a la pantalla: $q ms\n\n") }
        listOf("Exportar con filtro" to Edicion(filtro = "Agfa AU1"), "Exportar con Dream 2" to Edicion(filtro = "fx:dream2")).forEach { (n, e) -> var k = 0; val a = t { k = Motor.exporta(s, e.json(), false, 95).size }; o.append("$n: ${"%.1f".format(java.util.Locale.ROOT, a / 1000.0).replace('.', ',')} s (${k / 1024 / 1024} MB)\n") }
        return o.toString().also { println("EDITOR2-MEDIDA\n$it\nEDITOR2-FIN") }
    }
}

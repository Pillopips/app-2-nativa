package com.pillopips.editor2

import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp

/** El editor en una ventana ancha: herramientas y edición a la izquierda, la foto en el centro y los preajustes a la derecha. Maqueta: tools/maqueta-windows. */
@Composable fun EditorAncho(m: Modelo, cam: Camara, hoja: (String) -> Unit, sale: () -> Unit) {
    var tab by remember { mutableStateOf("ajustes") }
    fun ve(t: String) { if (t == tab) return; if (tab == "recortar") m.recorta(false); tab = t; if (t == "recortar") m.recorta(true) }
    DisposableEffect(Unit) { onDispose { if (m.recortando) m.recorta(false) } }
    Column(Modifier.fillMaxSize().background(D.fondo)) {
        Cabecera(m, cam, hoja, sale); Raya()
        Row(Modifier.weight(1f)) {
            Herramientas(tab) { ve(it) }; RayaV()
            Box(Modifier.width(340.dp).fillMaxHeight().background(D.panel)) { key(tab) { val s = rememberScrollState()
                Column(Modifier.fillMaxSize().verticalScroll(s).padding(bottom = 32.dp)) { when (tab) { "ajustes" -> Ajustes(m) { hoja("organizar") }; "historial" -> HistorialAncho(m); "efectos" -> EfectosAncho(m); "recortar" -> Recortar(m); "bordes" -> BordesAncho(m); "capas" -> CapasAncho(m); "pincel" -> PincelAncho(m); else -> FormulasAncho(m) { hoja("formula") } } }
                Sistema.BarraScroll(s, Modifier.align(Alignment.CenterEnd)) } }
            RayaV()
            Box(Modifier.weight(1f).fillMaxHeight()) {
                Lienzo(m, Modifier.fillMaxSize(), cam, PaddingValues(start = 28.dp, end = 28.dp, top = 24.dp, bottom = 34.dp), true)
                Row(Modifier.align(Alignment.BottomCenter).fillMaxWidth().height(30.dp).background(if (cam.z > 1f) D.fondo.copy(alpha = 0.72f) else Color.Transparent).padding(horizontal = 14.dp), Arrangement.SpaceBetween, Alignment.CenterVertically) {
                    Texto(if (m.ocupado && m.ancho == 0) "" else "${m.ancho} × ${m.alto} · ${m.foto.nombre.substringAfterLast('.', "").uppercase()}", 12f, D.apagado); Texto(if (m.comparando) "Foto original" else if (m.recortando) "Arrastra las esquinas o mueve el marco" else if (m.pintando) "Botón izquierdo: pintar · Derecho: mover la foto · Rueda: ampliar" else if (m.capaAbierta != null) "Arrastra para mover la capa · Botón derecho: mover la vista · Rueda: ampliar" else if (m.lunaAbierta) "Clic: señalar la luna · Rueda: ampliar" else "Rueda: ampliar · Doble clic: 250 %", 12f, D.apagado) }
            }
            RayaV(); Preajustes(m)
        }
    }
}
@Composable private fun Raya() = Box(Modifier.fillMaxWidth().height(1.dp).background(D.linea))
@Composable private fun RayaV(alto: Dp = Dp.Unspecified, color: Color = D.linea) = Box((if (alto == Dp.Unspecified) Modifier.fillMaxHeight() else Modifier.height(alto)).width(1.dp).background(color))

@Composable private fun Cabecera(m: Modelo, cam: Camara, hoja: (String) -> Unit, sale: () -> Unit) = Box(Modifier.fillMaxWidth().height(52.dp).background(D.panel).padding(horizontal = 12.dp), Alignment.Center) {
    Row(Modifier.align(Alignment.CenterStart).fillMaxWidth(0.34f), Arrangement.spacedBy(10.dp), Alignment.CenterVertically) {
        Sistema.Pista("Volver al Estudio (Esc)") { Row(Modifier.height(34.dp).pulsa(f = sale).padding(start = 6.dp, end = 12.dp), Arrangement.spacedBy(4.dp), Alignment.CenterVertically) { Dibujo(Dibujos.vuelve); Texto("Estudio", 13f, D.texto, FontWeight.SemiBold) } }
        Texto((m.foto.carpeta?.let { "$it / " } ?: "") + m.foto.nombre, 13f, D.apagado)
    }
    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(2.dp)) {
        BotonDibujo(Dibujos.deshace, "Deshacer (Ctrl+Z)", 36.dp, tam = 19.dp, si = m.puedeDeshacer) { m.deshace() }; BotonDibujo(Dibujos.rehace, "Rehacer (Ctrl+Y)", 36.dp, tam = 19.dp, si = m.puedeRehacer) { m.rehace() }
        Box(Modifier.padding(horizontal = 8.dp)) { RayaV(20.dp, D.separa) }
        Sistema.Pista("Mantén pulsado para ver la foto original (barra espaciadora)") { Row(Modifier.height(34.dp).pulsa {}.pointerInput(Unit) { awaitEachGesture { awaitFirstDown(requireUnconsumed = false); m.comparando = true; try { do { val e = awaitPointerEvent() } while (e.changes.any { it.pressed }) } finally { m.comparando = false } } }.padding(horizontal = 12.dp), Arrangement.spacedBy(7.dp), Alignment.CenterVertically) { Dibujo(Dibujos.ojo); Texto("Ver original") } }
        Box(Modifier.padding(horizontal = 8.dp)) { RayaV(20.dp, D.separa) }
        Sistema.Pista("Alejar (Ctrl y −)") { Box(Modifier.size(34.dp).pulsa { cam.amplia(1 / 1.4f) }, Alignment.Center) { Texto("−", 18f) } }
        Sistema.Pista("Ajustar a la ventana (Ctrl+0)") { Box(Modifier.width(76.dp).height(34.dp).pulsa { cam.ajusta() }, Alignment.Center) { Texto(if (cam.z == 1f) "Ajustada" else "${Math.round(cam.z * 100)} %") } }
        Sistema.Pista("Acercar (Ctrl y +)") { Box(Modifier.size(34.dp).pulsa { cam.amplia(1.4f) }, Alignment.Center) { Texto("+", 18f) } }
    }
    Row(Modifier.align(Alignment.CenterEnd), Arrangement.spacedBy(8.dp)) {
        BotonTexto("Restablecer todo", color = D.suave, si = m.tocada) { m.restablece() }; Sistema.Pista("Guardar o compartir (Ctrl+S)") { BotonBlanco("Guardar", si = !m.ocupado && m.error == null) { hoja("guardar") } }
    }
}

private class Tab(val id: String, val t: String, val d: String, val pista: String, val si: Boolean = true)
private val tabs = listOf(Tab("ajustes", "Ajustes", Dibujos.ajustes, "Luz, color, detalle, grano y curvas"), Tab("efectos", "Efectos", Dibujos.efectos, "Flash, halación, fugas de luz…"), Tab("recortar", "Recortar", Dibujos.recortar, "Recortar, girar y enderezar"), Tab("bordes", "Bordes", Dibujos.bordes, "Marcos"),
    Tab("capas", "Capas", Dibujos.capas, "Otro filtro, una foto, una fuga o polvo encima, y la doble exposición"), Tab("pincel", "Pincel", Dibujos.pincel, "Oscurecer o aclarar pintando"), Tab("formulas", "Fórmulas", Dibujos.formulas, "Tus ediciones guardadas"), Tab("historial", "Historial", Dibujos.historial, "Lo que lleva la foto y los pasos que has dado"))
@Composable private fun Herramientas(tab: String, ve: (String) -> Unit) = Column(Modifier.width(72.dp).fillMaxHeight().background(D.panel).padding(horizontal = 6.dp, vertical = 8.dp), Arrangement.spacedBy(4.dp)) {
    tabs.forEach { t -> val on = t.id == tab; val c = if (!t.si) D.no else if (on) Color.White else D.suave
        Sistema.Pista(t.pista) { Column(Modifier.fillMaxWidth().height(56.dp).pulsa(t.si, if (on) D.puesto else Color.Transparent, if (on) D.puesto else D.encima, 8.dp) { ve(t.id) }, Arrangement.spacedBy(4.dp, Alignment.CenterVertically), Alignment.CenterHorizontally) { Dibujo(t.d, 21.dp, c); Texto(t.t, 11f, c, if (on) FontWeight.SemiBold else FontWeight.Normal) } } }
}

// ---------- izquierda ----------
private fun bits(e: Edicion, ids: List<String>) = e.tocado(ids)
@Composable private fun Mini(m: Modelo, p: Preajuste?, mo: Modifier) { val id = p?.id ?: ""; LaunchedEffect(id, m.ocupado) { if (!m.ocupado) m.mini(id) }
    Box(mo.clip(RoundedCornerShape(4.dp)).background(p?.let { if (it.colores.size > 1) Brush.linearGradient(it.colores.map { c -> hex(c) }) else SolidColor(hex(it.colores[0])) } ?: SolidColor(D.puesto))) { m.minis[id]?.let { Image(it, null, Modifier.fillMaxSize(), contentScale = ContentScale.Crop) } } }

/** El preajuste puesto, con todos sus controles a la vista. */
@Composable private fun Puesto(m: Modelo) { val e = m.edicion; val p = e.filtro?.let { Datos.todos[it] }
    Column(Modifier.fillMaxWidth().background(D.bloque).padding(horizontal = 16.dp, vertical = 12.dp)) {
        Row(Modifier.fillMaxWidth(), Arrangement.spacedBy(10.dp), Alignment.CenterVertically) {
            Mini(m, p, Modifier.size(40.dp)); Column(Modifier.weight(1f)) { Texto(p?.nombre ?: "Sin preajuste", 14f, D.texto, FontWeight.SemiBold); Texto(p?.let { Datos.familia(it) } ?: "Elige uno en la lista de la derecha", 12f, D.apagado) }
            if (p != null) Row { val f = p.id in Estudio.favoritos; BotonDibujo(Dibujos.estrella, if (f) "Quitar de favoritos" else "Añadir a favoritos", 32.dp, 32.dp, lleno = f, color = if (f) Color.White else D.texto) { Estudio.favorito(p.id) }; BotonDibujo(Dibujos.equis, "Quitar el preajuste", 32.dp, 32.dp, 17.dp) { m.pon(e.conFiltro(null)) } }
        }
        if (p != null) Column(Modifier.fillMaxWidth().padding(top = 8.dp)) {
            val id = p.id; val sub = remember(id) { Motor.subajustes(id) }
            BarraLibre(m, "Intensidad", e.fuerza, 0f, 1f, 1f, 12f) { x, v -> x.copy(fuerza = v) }
            if (sub > 0) BarraLibre(m, "Carácter", e.caracter, -6f, 6f, 0f, signo = true) { x, v -> x.copy(caracter = v) }; if (sub > 1) BarraLibre(m, "Calidez", e.calidez, -6f, 6f, 0f, signo = true) { x, v -> x.copy(calidez = v) }
            if (id.startsWith("fx:")) {
                BarraLibre(m, "Desenfoque", e.fxBlur, 0f, if (id.startsWith("fx:dream2")) 2f else 1f, 1f, 100f, false) { x, v -> x.copy(fxBlur = v) }; BarraLibre(m, "Ruido", e.fxGrain, 0f, 2f, 1f, 100f, false) { x, v -> x.copy(fxGrain = v) }
                BarraLibre(m, "Sujeto nítido", e.fxSharp, 0f, 1f, Datos.nitido(id), 100f, false) { x, v -> x.copy(fxSharp = v) }; if (!id.startsWith("fx:impreso")) BarraLibre(m, "Silueta", e.fxSil, 0f, 1f, 0f, 100f, false) { x, v -> x.copy(fxSil = v) }
                Datos.paletas(id)?.let { ps -> Row(Modifier.fillMaxWidth().padding(vertical = 8.dp), Arrangement.spacedBy(8.dp), Alignment.CenterVertically) { Texto("Paleta", 13f, D.suave, m = Modifier.width(104.dp)); Row(horizontalArrangement = Arrangement.spacedBy(if (ps.size > 6) 5.dp else 9.dp)) { ps.forEachIndexed { k, (n, c) -> Color1(n, Brush.verticalGradient(c.map { hex(it) }), e.fxPal == k, 22.dp) { m.pon(e.copy(fxPal = k)) } } } } }
            }
        }
    }
    Raya()
}
@Composable private fun Ajustes(m: Modelo, organiza: () -> Unit) { val e = m.edicion
    Puesto(m)
    @Composable fun de(t: String, l: List<Pair<String, String>>) = Seccion(t, bits(e, l.map { it.first })) { l.forEach { (id, n) -> BarraAjuste(m, id, n) } }
    // (el de la luna no se queda abierto de una foto a otra: mientras lo está, la foto se ve sin marco y un clic la señala)
    DisposableEffect(Unit) { onDispose { Estudio.abiertas.remove("Luna") } }
    // en el orden que haya puesto el usuario (Organizar.kt)
    Estudio.ordenados(APARTADOS, Estudio.ordenSecc).forEach { t -> key(t) { when (t) {
        "Luz" -> de("Luz", listOf("exposure" to "Exposición", "contrast" to "Contraste", "highlights" to "Altas luces", "shadows" to "Sombras", "whites" to "Blancos", "blacks" to "Negros"))
        "Color" -> de("Color", listOf("temp" to "Temperatura", "tint" to "Matiz", "saturation" to "Saturación", "vibrance" to "Vibrance", "skin" to "Tono de piel", "skinRange" to "Alcance de la piel"))
        "Detalle" -> de("Detalle", listOf("sharpen" to "Afilar", "clarity" to "Claridad"))
        "Luna" -> Seccion("Luna", e.conLuna) { ControlLuna(m, false) { mueve -> Column { BarraLibre(m, "Intensidad", e.valorLuna, 0f, 12f, LUNA) { x, v -> x.copy(luna = v) }
                BarraLibre(m, "Resplandor", e.lunaLuz, 0f, 12f, 0f) { x, v -> x.copy(lunaLuz = v) }; BarraLibre(m, "Tamaño", e.lunaTam, -6f, 6f, 0f, signo = true) { x, v -> mueve(); x.copy(lunaTam = v) } } }
            BotonTexto("Restablecer la luna", color = D.suave, alto = 28.dp, si = e.conLuna) { m.restableceLuna() } }
        "Grano" -> Seccion("Grano", bits(e, Datos.granoIds)) { val g = Datos.granos.firstOrNull { it.p.all { (k, x) -> kotlin.math.abs(e.ve(k) - x) < 0.006f } }; var fino by remember { mutableStateOf(false) }
            Row(Modifier.fillMaxWidth().padding(bottom = 6.dp), Arrangement.spacedBy(8.dp), Alignment.CenterVertically) { Texto("Tipo", 13f, D.suave, m = Modifier.width(104.dp)); Desplegable(g?.nombre ?: if (e.ve("grain") > 0f) "A tu gusto" else "Elige un tipo", Datos.granos.map { it.nombre to it.nombre }, g?.nombre, alto = 28.dp, base = D.boton) { n -> Datos.granos.firstOrNull { it.nombre == n }?.let { m.pon(m.edicion.copy(fGrain = 0f).con(it.p)) } } }
            BarraAjuste(m, "grain", "Intensidad"); BarraAjuste(m, "grainSize", "Tamaño"); BarraAjuste(m, "grainColor", "Color")
            MasAjustes(fino) { fino = !fino }; if (fino) { BarraAjuste(m, "grainRough", "Nitidez"); Datos.ajustes.filter { it.grupo == "Grano avanzado" }.forEach { BarraAjuste(m, it.id, it.nombre) } } }
        "Curvas" -> Seccion("Curvas", e.curvas.any { it != RECTA }) { var k by remember { mutableStateOf(0) }; val c = listOf("RGB", "Rojo", "Verde", "Azul")
            Rejilla(c, 4, 4.dp) { t, mo -> Opcion(t, c[k] == t, mo, 28.dp) { k = c.indexOf(t) } }; CuadroCurva(m, k, Modifier.padding(top = 8.dp).fillMaxWidth().aspectRatio(1.36f)); Box(Modifier.padding(top = 6.dp)) { BotonTexto("Restablecer la curva", color = D.suave, alto = 28.dp, si = e.curvas[k] != RECTA) { m.pon(e.copy(curvas = e.curvas.toMutableList().also { it[k] = RECTA })) } } }
        "HSL" -> Seccion("HSL", bits(e, Datos.hslIds)) { var k by remember { mutableStateOf(0) }
            Row(Modifier.fillMaxWidth().padding(top = 4.dp, bottom = 10.dp, start = 4.dp, end = 4.dp), Arrangement.SpaceBetween) { Datos.bandas.forEachIndexed { j, b -> Color1(b.first, SolidColor(b.second), j == k) { k = j } } }
            val c = coloresHsl(k); BarraAjuste(m, "hslH$k", "Tono", c[0]); BarraAjuste(m, "hslS$k", "Saturación", c[1]); BarraAjuste(m, "hslL$k", "Luminosidad", c[2]) }
        "Tono dividido" -> Seccion("Tono dividido", bits(e, Datos.divididoIds)) { var k by remember { mutableStateOf(0) }; val zs = listOf("Sombras", "Medios", "Luces"); val z = listOf("sh", "mid", "hi")[k]; val sat = e.ve("${z}Sat"); val hue = e.ve("${z}Hue")
            Rejilla(zs, 3, 4.dp) { t, mo -> Opcion(t, zs[k] == t, mo, 28.dp) { k = zs.indexOf(t) } }
            Row(Modifier.fillMaxWidth().padding(top = 12.dp, bottom = 8.dp, start = 4.dp, end = 4.dp), Arrangement.SpaceBetween) { coloresDivididos.forEach { (c, h) -> val dh = ((hue - h + 540) % 360) - 180; Color1("Teñir de este color", SolidColor(hex(c)), sat >= 0.005f && kotlin.math.abs(dh) < 6) { m.pon(e.con("${z}Hue", h).let { if (it.ve("${z}Sat") < 0.005f) it.con("${z}Sat", 0.5f) else it }) } } }
            BarraAjuste(m, "${z}Sat", "Intensidad"); BarraAjuste(m, "${z}Hue", "Tono") }
        "Acabado" -> de("Acabado", listOf("fade" to "Descoloración", "rolloff" to "Suavizar luces", "vignette" to "Estampa"))
    } } }
    Box(Modifier.padding(horizontal = 4.dp, vertical = 10.dp)) { BotonTexto("Organizar los apartados", color = D.apagado, alto = 30.dp, f = organiza) }
}
@Composable private fun MasAjustes(on: Boolean, f: () -> Unit) = Box(Modifier.padding(top = 2.dp)) { Row(Modifier.height(28.dp).pulsa(f = f).padding(horizontal = 6.dp), Arrangement.spacedBy(6.dp), Alignment.CenterVertically) { Texto(if (on) "Menos ajustes" else "Más ajustes", 13f, D.suave); Icono(if (on) "i-up" else "i-down", 13.dp, D.apagado, 2f) } }
@Composable private fun SemillaAncha(m: Modelo, id: String, t: String) = Row(Modifier.fillMaxWidth().height(32.dp), Arrangement.spacedBy(8.dp), Alignment.CenterVertically) { Texto(t, 13f, D.suave, m = Modifier.width(104.dp)); BotonTexto("Otra al azar", base = D.boton, alto = 28.dp) { m.pon(m.edicion.con(id, kotlin.random.Random.nextInt(1, 10000).toFloat())) }; Texto("n.º ${Math.round(m.edicion.ve(id))}", 12f, D.apagado) }

@Composable private fun EfectosAncho(m: Modelo) {
    @Composable fun pieza(p: Pieza, t: String) { val ids = p.items.map { it.id } + listOfNotNull(p.opciones?.id, p.semilla)
        Seccion(t, bits(m.edicion, ids)) { p.opciones?.let { o -> Fichas(o.nombres, { it == opcionDe(m.edicion, o) }, Modifier.padding(bottom = 8.dp)) { i -> m.pon(conOpcion(m.edicion, o, i)) } }; p.items.forEach { BarraAjuste(m, it.id, it.nombre) }; p.semilla?.let { SemillaAncha(m, it, "Variante") } } }
    val orden = listOf("Flash", "Resplandor", "Halación", "Fuga de luz", "Polvo y arañazos", "Aberración cromática", "Dreamy")
    Datos.efectos.sortedBy { orden.indexOf(it.nombre).let { i -> if (i < 0) 99 else i } }.forEach { pieza(it, it.nombre) }
    Texto("Piezas de Dream", 12f, D.apagado, FontWeight.SemiBold, Modifier.padding(start = 16.dp, top = 18.dp, bottom = 8.dp)); Raya(); Datos.piezasDream.forEach { pieza(it, "${it.nombre} de Dream") }
}
@Composable private fun ColumnScope.Recortar(m: Modelo) { val g = m.edicion.geo; fun p(n: Geo) = m.pon(m.edicion.copy(geo = n.copy(w = 0f, h = 0f, ox = 0f, oy = 0f)))
    Column(Modifier.fillMaxWidth().padding(16.dp)) {
        Rotulo("Formato"); Rejilla(listOf("free" to "Libre", "orig" to "Original", "1:1" to "1:1", "4:5" to "4:5", "3:4" to "3:4", "2:3" to "2:3", "3:2" to "3:2", "16:9" to "16:9", "9:16" to "9:16"), 3) { (k, n), mo -> Opcion(n, g.aspecto == k, mo) { p(g.copy(aspecto = k)) } }
        Rotulo("Girar", 20.dp); Rejilla(listOf("Izquierda" to g.copy(cuarto = (g.cuarto + 3) % 4), "Derecha" to g.copy(cuarto = (g.cuarto + 1) % 4), "Espejo" to g.copy(espejo = !g.espejo)), 3) { (n, x), mo -> Opcion(n, false, mo) { p(x) } }
    }
    Raya(); Seccion("Enderezar", g.angulo != 0f) { BarraLibre(m, "Ángulo", g.angulo, -45f, 45f, 0f, signo = true) { x, v -> x.copy(geo = x.geo.copy(angulo = v, w = 0f, h = 0f, ox = 0f, oy = 0f)) } }
    Box(Modifier.padding(horizontal = 16.dp, vertical = 14.dp)) { BotonTexto("Quitar el recorte", base = D.boton, si = !g.recta) { m.pon(m.edicion.copy(geo = Geo())) } }
}
@Composable private fun ColumnScope.BordesAncho(m: Modelo) { val e = m.edicion; val st = Math.round(e.ve("frStyle")); var otro by remember { mutableStateOf(false) }
    Column(Modifier.fillMaxWidth().padding(16.dp)) {
        Rotulo("Marco"); Rejilla(listOf(0, 1, 2, 4, 6, 7, 8, 9), 2) { k, mo -> Opcion(Datos.marcos[k], st == k, mo) { m.pon(if (k == 0) e.sin(Datos.marcoIds) else conMarco(if (st == 0) e.con("frFit", 2f) else e, k)) } }
        if (st > 0) {
            Rotulo("Color", 20.dp); Row(Modifier.fillMaxWidth().padding(start = 4.dp), Arrangement.spacedBy(12.dp), Alignment.CenterVertically) { val ns = listOf("Blanco", "Negro", "Gris claro", "Gris", "Crema", "Amarillo", "Naranja"); coloresMarco.forEachIndexed { i, c -> Color1(ns[i], SolidColor(Color.hsl(c[0], c[1], c[2])), colorMarco(e, c), 26.dp) { m.pon(e.con(mapOf("frHue" to c[0], "frSat" to c[1], "frLum" to c[2]))) } } }
            Box(Modifier.padding(top = 8.dp)) { BotonTexto(if (otro) "Ocultar el color a medida" else "Color a medida", color = D.suave, alto = 28.dp) { otro = !otro } }; if (otro) { BarraAjuste(m, "frHue", "Tono"); BarraAjuste(m, "frSat", "Intensidad"); BarraAjuste(m, "frLum", "Brillo") }
            Rotulo("Tamaño de la foto", 14.dp); val fs = listOf("Mantener", "Iguales", "Cuadrado"); Rejilla(fs, 3) { t, mo -> Opcion(t, Math.round(e.ve("frFit")) == fs.indexOf(t), mo) { m.pon(e.con("frFit", fs.indexOf(t).toFloat())) } }
        }
    }
    if (st > 0) { Raya(); Seccion("Medidas", bits(e, listOf("frThick", "frRound", "frShadow", "frRough"))) { BarraAjuste(m, "frThick", "Grosor"); BarraAjuste(m, "frRound", "Esquinas"); BarraAjuste(m, "frShadow", "Sombra"); if (st >= 6) { BarraAjuste(m, "frRough", "Irregularidad"); SemillaAncha(m, "frSeed", "Variante") } } }
}
private fun cuenta(e: Edicion): String { val n = e.v.size + (if (e.curvas.any { it != RECTA }) 1 else 0) + (if (e.conLuna) 1 else 0) + e.capas.size; return listOfNotNull(e.filtro?.let { Datos.todos[it]?.nombre }, if (n == 1) "1 ajuste" else if (n > 1) "$n ajustes" else null).joinToString(" · ") }
@Composable private fun FormulasAncho(m: Modelo, nueva: () -> Unit) = Column(Modifier.fillMaxWidth().padding(16.dp), Arrangement.spacedBy(6.dp)) {
    BotonBlanco("Guardar esta edición como fórmula", Modifier.fillMaxWidth(), 38.dp, !m.edicion.limpia, nueva)
    if (Estudio.formulas.isEmpty()) Texto("Una fórmula guarda todos los ajustes de una foto para ponerlos en otras con un clic.", 13f, D.apagado, lineas = 3, renglon = 19f, m = Modifier.padding(top = 10.dp))
    Estudio.formulas.forEach { q -> Row(Modifier.fillMaxWidth().height(48.dp).pulsa(true, Color(0xff1f1f22)) { m.pon(q.edicion.para(m.edicion)) }.padding(start = 12.dp, end = 6.dp), Arrangement.spacedBy(8.dp), Alignment.CenterVertically) {
        Column(Modifier.weight(1f)) { Texto(q.nombre); Texto(cuenta(q.edicion), 12f, D.apagado) }; BotonDibujo(Dibujos.equis, "Borrar la fórmula", 28.dp, 28.dp, 14.dp, color = D.apagado) { Estudio.formulas.remove(q); Estudio.guardaPrefs() } } }
}

// ---------- derecha ----------
class Grupo(val t: String, val l: List<Preajuste>)
private val categorias = listOf("Todos", "Favoritos", "Más usados", "Dream", "Carácter y Calidez", "VSCO", "Película", "Tendencia", "Looks")
@OptIn(ExperimentalFoundationApi::class, ExperimentalLayoutApi::class)
@Composable private fun Preajustes(m: Modelo) {
    var cat by remember { mutableStateOf("Todos") }; var q by remember { mutableStateOf("") }; val s = rememberLazyListState(); val favs = Estudio.favoritos.toList(); val usos = Estudio.usos.isNotEmpty(); val entro = remember { m.edicion.filtro }
    val grupos = remember(cat, q, favs) {
        val t = q.trim(); if (t.isNotEmpty()) Datos.grupos.mapNotNull { g -> (if (g.t.contains(t, true)) g.l else g.l.filter { it.nombre.contains(t, true) || it.grupo.contains(t, true) }).takeIf { it.isNotEmpty() }?.let { Grupo(g.t, it) } }
        else when (cat) { "Todos" -> (entro?.let { Datos.todos[it] }?.takeIf { it.viejo }?.let { listOf(Grupo("En esta foto", listOf(it))) } ?: emptyList()) + Datos.grupos; "Favoritos" -> listOf(Grupo("Favoritos", favs.mapNotNull { Datos.todos[it] })).filter { it.l.isNotEmpty() }; "Más usados" -> listOf(Grupo("Más usados", Estudio.masUsados)).filter { it.l.isNotEmpty() }
            "Dream" -> Datos.grupos.filter { it.t == "Dream e Impreso" }; "VSCO" -> Datos.grupos.filter { it.t !in listOf("Dream e Impreso", "Película", "Tendencia", "Looks") }; else -> Datos.grupos.filter { it.t == cat } }
    }
    LaunchedEffect(cat, q) { s.scrollToItem(0) }
    Column(Modifier.width(316.dp).fillMaxHeight().background(D.panel)) {
        Column(Modifier.fillMaxWidth().padding(start = 14.dp, end = 14.dp, top = 12.dp, bottom = 10.dp), Arrangement.spacedBy(10.dp)) {
            Buscador(q, "Buscar: AU5, Portra, Dream…", Modifier.fillMaxWidth()) { q = it }; val cs = categorias.filter { it != "Más usados" || usos }; Fichas(cs, { q.isBlank() && cs[it] == cat }) { cat = cs[it]; q = "" } }
        Box(Modifier.weight(1f).fillMaxWidth()) {
            if (grupos.isEmpty()) Texto(if (q.isNotBlank()) "No hay ningún preajuste con «${q.trim()}»." else "Marca la estrella de un preajuste para tenerlo aquí.", 13f, D.apagado, lineas = 3, renglon = 20f, m = Modifier.padding(horizontal = 14.dp, vertical = 24.dp))
            LazyColumn(Modifier.fillMaxSize(), s, PaddingValues(bottom = 24.dp)) { grupos.forEach { g ->
                stickyHeader(key = "t:${g.t}") { Row(Modifier.fillMaxWidth().background(D.panel).padding(start = 14.dp, end = 18.dp, top = 9.dp, bottom = 5.dp), Arrangement.SpaceBetween) { Texto(g.t, 12f, D.suave, FontWeight.SemiBold); Texto("${g.l.size}", 12f, D.apagado) } }
                items(g.l.chunked(3), key = { f -> "${g.t}:${f[0].id}" }) { f -> Row(Modifier.fillMaxWidth().padding(start = 14.dp, end = 18.dp, top = 4.dp, bottom = 6.dp), Arrangement.spacedBy(10.dp)) { f.forEach { p -> FichaAncha(m, p, Modifier.weight(1f)) }; repeat(3 - f.size) { Spacer(Modifier.weight(1f)) } } }
            } }
            Sistema.BarraScroll(s, Modifier.align(Alignment.CenterEnd))
        }
    }
}
@Composable private fun FichaAncha(m: Modelo, p: Preajuste, mo: Modifier) { val on = m.edicion.filtro == p.id
    Column(mo.toca { if (!on) m.pon(m.edicion.conFiltro(p.id)) }, Arrangement.spacedBy(5.dp)) {
        Box(Modifier.fillMaxWidth().aspectRatio(1f).aro(on)) { Mini(m, p, Modifier.fillMaxSize()); if (p.id in Estudio.favoritos) Box(Modifier.align(Alignment.TopEnd).padding(5.dp)) { Dibujo(Dibujos.estrella, 13.dp, Color.White, lleno = true) } }
        Texto(p.nombre, 12f, if (on) Color.White else D.suave, if (on) FontWeight.SemiBold else FontWeight.Normal, lineas = 2, renglon = 15f)
    } }

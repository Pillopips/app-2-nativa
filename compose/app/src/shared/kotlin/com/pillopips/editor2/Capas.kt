package com.pillopips.editor2

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.foundation.lazy.grid.rememberLazyGridState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.json.JSONObject
import java.util.UUID
import kotlin.math.pow
import kotlin.random.Random

/**
 * Una capa, como en el iPhone (Layers.swift). Hay dos clases: las de «Capas» (`encima`), que van sobre el resultado ya terminado (otro preajuste, otra
 * foto, una fuga de luz o polvo), y las tomas de la doble exposición, que se exponen antes del filtro, como en un carrete.
 */
data class Capa(
    val clase: String, val nombre: String, val id: String = UUID.randomUUID().toString().uppercase(), val ve: Boolean = true, val op: Float = 1f, val modo: Int = 0, val arriba: Boolean = false, val encima: Boolean = false, val look: String? = null,
    val img: String? = null, val s: Float = 0f, val giro: Float = 0f, val x: Float = 0f, val y: Float = 0f, val fx: Boolean = false, val fy: Boolean = false, val bn: Boolean = false,
    val tipo: Int = 6, val tono: Float = 0f, val angulo: Float = 0f, val cantidad: Float = 0.8f, val semilla: Int = 1, val ev: Float = 0f, val bev: Float = 0f
) {
    val esToma get() = clase == "photo" && modo >= 15
    val titulo get() = if (clase == "look") look?.let { Datos.todos[it]?.nombre } ?: "Filtro" else nombre
    fun json(): JSONObject = JSONObject().put("id", id).put("kind", clase).put("name", nombre).put("vis", ve).put("op", op.toDouble()).put("blend", modo).put("top", arriba).put("s", s.toDouble()).put("rot", giro.toDouble()).put("x", x.toDouble()).put("y", y.toDouble()).put("fx", fx).put("fy", fy).put("mono", bn)
        .put("type", tipo).put("hue", tono.toDouble()).put("angle", angulo.toDouble()).put("amt", cantidad.toDouble()).put("seed", semilla).put("ev", ev.toDouble()).put("bev", bev.toDouble()).put("over", encima).also { j -> look?.let { j.put("look", it) }; img?.let { j.put("img", it) } }

    companion object {
        const val MAX = 4
        /** Mezclas de las capas y modos de la doble exposición, con el número del sombreador. */
        val mezclas = listOf(0 to "Normal", 2 to "Aclarar", 1 to "Oscurecer", 3 to "Contraste", 4 to "Suave", 13 to "Color")
        val modos = listOf(15 to "Negativo", 16 to "Diapositiva", 22 to "Relleno", 17 to "Sándwich", 18 to "Laboratorio", 19 to "Media", 20 to "Aclarar", 21 to "Oscurecer")
        /** La exposición con la que empieza cada toma: en Negativo y Diapositiva la luz se suma, así que las dos van más bajas. */
        fun evDe(modo: Int) = if (modo == 15 || modo == 16) -1.4f else 0f
        fun bevDe(modo: Int) = if (modo == 15 || modo == 16) -0.4f else 0f
        fun semilla() = Random.nextInt(1, 10000)
        fun filtro() = Capa("look", "Filtro", op = 0.5f, encima = true)
        fun foto(img: String) = Capa("photo", "Foto", op = 0.7f, modo = 2, encima = true, img = img)
        fun fuga() = Capa("leak", "Fuga de luz", op = 0.8f, modo = 2, encima = true, tono = Datos.porId["leakHue"]?.def ?: 0f, angulo = Datos.porId["leakAngle"]?.def ?: 0f, semilla = semilla())
        fun polvo() = Capa("dust", "Polvo", op = 0.8f, modo = 2, encima = true, cantidad = 0.6f, semilla = semilla())
        fun de(j: JSONObject): Capa? {
            fun f(k: String, d: Float) = j.optDouble(k, d.toDouble()).toFloat()
            fun t(k: String) = if (j.isNull(k)) null else j.optString(k).ifEmpty { null }
            val c = t("kind") ?: return null; if (c !in listOf("look", "photo", "leak", "dust")) return null
            return Capa(c, t("name") ?: "Capa", t("id") ?: UUID.randomUUID().toString().uppercase(), j.optBoolean("vis", true), f("op", 1f), j.optInt("blend"), j.optBoolean("top"), j.optBoolean("over"), t("look"), t("img"), f("s", 0f), f("rot", 0f), f("x", 0f), f("y", 0f), j.optBoolean("fx"), j.optBoolean("fy"), j.optBoolean("mono"),
                j.optInt("type", 6), f("hue", 0f), f("angle", 0f), f("amt", 0.8f), j.optInt("seed", 1), f("ev", 0f), f("bev", 0f))
        }
    }
}

// ---------- lo que se hace con ellas ----------
val Edicion.encima get() = capas.filter { it.encima }
val Edicion.tomas get() = capas.filter { it.esToma }
fun Edicion.capa(id: String?) = capas.firstOrNull { it.id == id }
fun Edicion.conCapa(id: String, f: (Capa) -> Capa) = copy(capas = capas.map { if (it.id == id) f(it) else it })
fun Edicion.sinCapa(id: String) = copy(capas = capas.filter { it.id != id })
/** Sube o baja una capa un puesto entre las demás. */
fun Edicion.mueveCapa(id: String, sube: Boolean): Edicion { val ix = capas.indices.filter { capas[it].encima }; val k = ix.indexOfFirst { capas[it].id == id }; val o = if (sube) k + 1 else k - 1; if (k < 0 || o !in ix.indices) return this; val l = capas.toMutableList(); val a = l[ix[k]]; l[ix[k]] = l[ix[o]]; l[ix[o]] = a; return copy(capas = l) }
/** Otra toma: empieza con el modo y la exposición de las que ya hay. */
fun Edicion.conToma(img: String): Edicion { val t = tomas; val modo = t.firstOrNull()?.modo ?: 15; return copy(capas = capas + Capa("photo", "Toma ${t.size + 2}", modo = modo, img = img, ev = t.firstOrNull()?.ev ?: Capa.evDe(modo), bev = if (t.isEmpty()) Capa.bevDe(modo) else 0f)) }
/** La doble exposición tiene un solo modo, como el sistema analógico al que imita. */
fun Edicion.conModo(modo: Int): Edicion { var una = true; return copy(capas = capas.map { if (!it.esToma) it else it.copy(modo = modo, ev = Capa.evDe(modo), bev = if (una) Capa.bevDe(modo) else 0f).also { una = false } }) }
/** Si se quita la primera, la exposición de la foto de abajo pasa a la siguiente. */
fun Edicion.sinToma(id: String): Edicion { val t = tomas; val e = sinCapa(id); val s = e.tomas.firstOrNull(); return if (t.firstOrNull()?.id == id && s != null) e.conCapa(s.id) { it.copy(bev = t[0].bev) } else e }
/** Las capas de filtro sin filtro elegido no se quedan. */
fun Edicion.sinVacias() = if (capas.any { it.encima && it.clase == "look" && it.look == null }) copy(capas = capas.filter { !(it.encima && it.clase == "look" && it.look == null) }) else this

private fun pct(x: Float) = "${Math.round(x * 100)}%"
private fun tam(s: Float) = pct(2f.pow(s))
private fun ev(x: Float) = if (kotlin.math.abs(x) < 0.05f) "0" else "%+.1f".format(java.util.Locale.ROOT, x).replace('.', ',').replace('-', '−')
private val tonos = (0..12).map { Color.hsv(it * 30f % 360f, 0.8f, 0.95f) }
private val fugas get() = Datos.efectos.first { it.nombre == "Fuga de luz" }.opciones!!.nombres
/** Carrete reutilizado: la segunda pasada no cae en el mismo sitio. */
private fun desplaza(c: Capa) = c.copy(x = (0.18f + 0.24f * Random.nextFloat()) * (if (Random.nextBoolean()) 1 else -1), y = -0.03f + 0.06f * Random.nextFloat())
private fun otra(c: Capa) = c.copy(semilla = Capa.semilla(), angulo = if (c.clase == "leak") Random.nextInt(0, 360).toFloat() else c.angulo)
private fun colores(c: Capa) = when (c.clase) { "look" -> c.look?.let { Datos.todos[it]?.colores }?.takeIf { it.size > 1 } ?: listOf("#3a3a40", "#7c7c84"); "photo" -> listOf("#2c2c31", "#55555c"); "leak" -> listOf("#7a2a12", "#ff9a4a"); else -> listOf("#26262a", "#8e8e95") }

/** Lo que se ve de una capa en pequeño: el preajuste sobre esta foto, la otra foto o los colores de lo que es. */
@Composable private fun MiniCapa(m: Modelo, c: Capa, mo: Modifier) {
    val foto by produceState<ImageBitmap?>(null, c.img) { value = c.img?.let { n -> withContext(Dispatchers.IO) { Estudio.miniCapa(n) } } }
    LaunchedEffect(c.look, m.ocupado) { if (!m.ocupado && c.look != null) m.mini(c.look) }
    Box(mo.background(Brush.linearGradient(colores(c).map { hex(it) }))) { (if (c.clase == "look") c.look?.let { m.minis[it] } else foto)?.let { Image(it, null, Modifier.fillMaxSize(), contentScale = ContentScale.Crop) } }
}
/** Elegir una foto para ponerla encima o como otra toma. `listo` recibe su archivo. */
@Composable fun eligeFoto(m: Modelo, toma: Boolean, listo: (String) -> Unit): () -> Unit { val a = rememberCoroutineScope(); val cl by rememberUpdatedState(listo); return Sistema.selectorUna { e -> a.launch { m.guardaFoto(e, toma)?.let { cl(it) } } } }
/** Mientras los controles de una capa de foto o de una toma están a la vista, arrastrar sobre la foto la mueve. */
@Composable private fun Mueve(m: Modelo, id: String?) = DisposableEffect(m, id) { m.capaAbierta = id; onDispose { if (m.capaAbierta == id) m.capaAbierta = null } }

// ---------- móvil ----------
/** Tercera pestaña de Efectos: «Añadir» y una ficha por capa, la de más arriba la primera. */
@Composable fun FilaCapas(m: Modelo, anade: () -> Unit, abre: (Capa) -> Unit) { val l = m.edicion.encima
    FilaLarga(Modifier.fillMaxWidth().height(102.dp).padding(horizontal = 12.dp), 6.dp) {
        if (l.size < Capa.MAX) Box(Modifier.size(72.dp, 95.dp).clip(RoundedCornerShape(3.dp)).border(1.3.dp, C.apagado, RoundedCornerShape(3.dp)).toca(f = anade), Alignment.Center) { Column(horizontalAlignment = Alignment.CenterHorizontally) { Icono("i-plus", 26.dp, C.suave); Texto("Añadir", 11f, C.suave) } }
        l.reversed().forEach { c -> Column(Modifier.width(72.dp).clip(RoundedCornerShape(3.dp)).alpha(if (c.ve) 1f else 0.4f).toca { abre(c) }) { MiniCapa(m, c, Modifier.size(72.dp)); Box(Modifier.fillMaxWidth().height(23.dp).background(C.alto3).padding(horizontal = 3.dp), Alignment.Center) { Texto(c.titulo, if (c.titulo.length > 10) 9f else 11f, Color.White, FontWeight.Bold, centro = true) } } }
        if (l.isEmpty()) Texto("Pon encima otro filtro, una foto, una fuga de luz o polvo, y elige cómo se mezcla y cuánto se nota.", 12.5f, C.apagado, lineas = 4, renglon = 17f, m = Modifier.width(236.dp).padding(start = 8.dp))
    }
}
/** Qué se puede añadir. */
@Composable fun HojaCapa(cierra: () -> Unit, foto: () -> Unit, pon: (Capa) -> Unit) = Hoja(cierra) { Texto("Añadir capa", 17f, peso = FontWeight.Bold)
    FilaHoja("i-filters", "Filtro o efecto", "La misma foto con otro preajuste") { pon(Capa.filtro()) }; FilaHoja("i-open", "Foto", "Otra imagen de tu galería") { cierra(); foto() }
    FilaHoja("t-leak", "Fuga de luz") { pon(Capa.fuga()) }; FilaHoja("t-dust", "Polvo y arañazos") { pon(Capa.polvo()) }
}

/** Los controles de una capa: qué lleva, cómo se mezcla y cuánto se nota. */
@Composable fun ColumnScope.PanelCapa(m: Modelo, id: String, quita: () -> Unit) {
    val c = m.edicion.capa(id) ?: return; val fija = { m.fija() }; fun cambia(f: (Capa) -> Capa) = m.cambia(m.edicion.conCapa(id, f))
    fun pon(f: (Capa) -> Capa) = m.pon(m.edicion.conCapa(id, f))
    Mueve(m, if (c.clase == "photo") id else null)
    when (c.clase) {
        "look" -> { var cat by remember { mutableStateOf(c.look?.let { l -> when { l.startsWith("fx:") -> "dream"; l.startsWith("look:film") -> "film"; l.startsWith("look:trend") -> "trend"; l.startsWith("look:") -> "look"; else -> "vsco" } } ?: "all") }
            Pestanas(listOf("all" to "Todos", "vsco" to "VSCO", "film" to "Película", "trend" to "Tendencia", "look" to "Looks", "dream" to "Dream"), cat) { cat = it }; Box(Modifier.fillMaxWidth().height(102.dp)) { key(cat) { TiraCapa(m, listaDe(cat), c.look) { l -> pon { it.copy(look = l) } } } } }
        "photo" -> { Deslizador("Tamaño", c.s, -2f, 2f, 0f, tam(c.s), null, fija) { v -> cambia { it.copy(s = v) } }; Deslizador("Giro", c.giro, -180f, 180f, 0f, "${Math.round(c.giro)}°", null, fija) { v -> cambia { it.copy(giro = v) } }
            FilaLarga(Modifier.fillMaxWidth().padding(vertical = 5.dp)) { Pastilla("Espejo", c.fx) { pon { it.copy(fx = !it.fx) } }; Pastilla("B/N", c.bn) { pon { it.copy(bn = !it.bn) } }; Pastilla("Centrar", false) { pon { it.copy(s = 0f, giro = 0f, x = 0f, y = 0f) } } } }
        "leak" -> { FilaLarga(Modifier.fillMaxWidth().padding(vertical = 5.dp)) { fugas.forEachIndexed { k, n -> Pastilla(n, c.tipo == k) { pon { it.copy(tipo = k) } } } }; Deslizador("Color", c.tono, 0f, 360f, 0f, "${Math.round(c.tono)}°", tonos, fija) { v -> cambia { it.copy(tono = v) } } }
        else -> Deslizador("Cantidad", c.cantidad, 0f, 1f, 0.6f, pct(c.cantidad), null, fija) { v -> cambia { it.copy(cantidad = v) } }
    }
    if (c.clase != "dust") FilaLarga(Modifier.fillMaxWidth().padding(vertical = 5.dp)) { Capa.mezclas.forEach { (k, n) -> Pastilla(n, c.modo == k) { pon { it.copy(modo = k) } } } }
    Deslizador("Opacidad", c.op, 0f, 1f, 1f, pct(c.op), null, fija) { v -> cambia { it.copy(op = v) } }
    val l = m.edicion.encima; val k = l.indexOfFirst { it.id == id }
    Row(Modifier.fillMaxWidth().padding(top = 4.dp), Arrangement.spacedBy(6.dp), Alignment.CenterVertically) {
        if (c.clase == "leak" || c.clase == "dust") Pastilla("Otra", false) { pon { otra(it) } }
        if (l.size > 1) { Pastilla("Subir", false, Modifier.alpha(if (k == l.size - 1) 0.35f else 1f)) { m.pon(m.edicion.mueveCapa(id, true)) }; Pastilla("Bajar", false, Modifier.alpha(if (k == 0) 0.35f else 1f)) { m.pon(m.edicion.mueveCapa(id, false)) } }
        Spacer(Modifier.weight(1f)); Boton(if (c.ve) "i-eye" else "i-eyeoff", 21.dp, color = C.suave) { pon { it.copy(ve = !it.ve) } }; Boton("i-trash", 20.dp, color = C.suave, f = quita)
    }
}

/** «Doble exposición»: el modo, la exposición de cada toma, su tamaño, y mover la de encima con el dedo. */
@Composable fun ColumnScope.PanelDoble(m: Modelo, idx: Int, sel: (Int) -> Unit) {
    val e = m.edicion; val l = e.tomas; val mas = eligeFoto(m, true) { n -> m.pon(m.edicion.conToma(n)); sel(m.edicion.tomas.size - 1) }
    @Composable fun anade(t: String) = Row(Modifier.padding(vertical = 4.dp).height(38.dp).clip(CircleShape).background(C.alto2).toca(!m.ocupado, mas).padding(horizontal = 16.dp), Arrangement.spacedBy(8.dp), Alignment.CenterVertically) { Icono("i-plus", 18.dp, C.texto, 1.8f); Texto(t, 13.5f, peso = FontWeight.SemiBold) }
    if (l.isEmpty()) { Mueve(m, null); Texto("Elige otra foto para exponerla encima, como en un carrete expuesto dos veces.", 13f, C.apagado, lineas = 3, renglon = 18f, m = Modifier.padding(vertical = 8.dp)); anade("Añadir toma desde la galería"); return }
    val k = idx.coerceIn(0, l.size - 1); val c = l[k]; val fija = { m.fija() }; Mueve(m, c.id); fun cambia(id: String, f: (Capa) -> Capa) = m.cambia(m.edicion.conCapa(id, f))
    fun pon(f: (Capa) -> Capa) = m.pon(m.edicion.conCapa(c.id, f))
    FilaLarga(Modifier.fillMaxWidth().padding(vertical = 5.dp)) { Capa.modos.forEach { (n, t) -> Pastilla(t, l[0].modo == n) { m.pon(m.edicion.conModo(n)) } } }
    if (l.size > 1) Pestanas(l.indices.map { "$it" to "Toma ${it + 2}" }, "$k") { sel(it.toInt()) }
    Deslizador("Toma 1", l[0].bev, -2f, 2f, 0f, ev(l[0].bev), null, fija) { v -> cambia(l[0].id) { it.copy(bev = v) } }
    Deslizador("Toma ${k + 2}", c.ev, -2f, 2f, 0f, ev(c.ev), null, fija) { v -> cambia(c.id) { it.copy(ev = v) } }
    Deslizador("Tamaño", c.s, -1f, 1f, 0f, tam(c.s), null, fija) { v -> cambia(c.id) { it.copy(s = v) } }
    Row(Modifier.fillMaxWidth().padding(top = 4.dp), Arrangement.spacedBy(6.dp), Alignment.CenterVertically) { Pastilla("Film swap", false) { pon { desplaza(it) } }; Pastilla("Centrar", false) { pon { it.copy(s = 0f, giro = 0f, x = 0f, y = 0f) } }; Pastilla("B/N", c.bn) { pon { it.copy(bn = !it.bn) } }; Spacer(Modifier.weight(1f)); Boton("i-trash", 20.dp, color = C.suave) { m.pon(m.edicion.sinToma(c.id)); sel(0) } }
    if (l.size < 2) anade("Añadir 3.ª toma"); Texto("Arrastra con un dedo sobre la foto para mover la toma.", 11.5f, C.apagado, lineas = 2)
}

/** «Sub y sobreexposición»: un dedo pinta sobre la foto y dos la amplían. `marca` = desde dónde se puede deshacer. */
@Composable fun ColumnScope.PanelPincel(m: Modelo, marca: Int) {
    DisposableEffect(m) { m.abrePincel(); onDispose { m.cierraPincel() } }
    Row(verticalAlignment = Alignment.CenterVertically) { Box(Modifier.weight(1f)) { Deslizador("Tamaño", m.pincelTam, 0f, 1f, 0.55f, "${Math.round(m.pincelTam * 12)}", null, {}) { m.pincelTam = it } }; Boton("i-undo", 22.dp, m.paso > marca) { m.deshace() }; Boton("i-redo", 22.dp, m.puedeRehacer) { m.rehace() } }
    Row(Modifier.fillMaxWidth().padding(top = 8.dp, bottom = 4.dp)) { listOf(true to "Subexponer", false to "Sobreexponer").forEach { (v, t) -> val on = m.pincelOscurece == v; Column(Modifier.weight(1f).toca { m.pincelOscurece = v }.padding(vertical = 4.dp), Arrangement.spacedBy(8.dp), Alignment.CenterHorizontally) {
        Box(Modifier.size(46.dp, 26.dp).clip(CircleShape).background(if (on) Color(0xff8c8c8c) else C.alto3).padding(1.dp), if (on) Alignment.CenterEnd else Alignment.CenterStart) { Box(Modifier.size(24.dp).clip(CircleShape).background(if (on) Color.White else C.tenue)) }; Texto(t, 12.5f, if (on) C.texto else C.apagado) } } }
}

// ---------- ventana ancha ----------
@Composable fun CapasAncho(m: Modelo) {
    val e = m.edicion; val l = e.encima; var sel by remember { mutableStateOf<String?>(null) }; val foto = eligeFoto(m, false) { val c = Capa.foto(it); m.pon(m.edicion.sinVacias().copy(capas = m.edicion.sinVacias().capas + c)); sel = c.id }
    val c = e.capa(sel); val hay = "Doble exposición" in Estudio.abiertas; var toma by remember { mutableStateOf(0) }; val t = e.tomas
    // lo que mueve el ratón sobre la foto: la capa de foto abierta o, si no hay ninguna, la toma
    Mueve(m, c?.takeIf { it.clase == "photo" }?.id ?: if (hay && c == null) t.getOrNull(toma.coerceIn(0, maxOf(0, t.size - 1)))?.id else null)
    DisposableEffect(m) { onDispose { val s = m.edicion.sinVacias(); if (s != m.edicion) m.pon(s) } }
    fun anade(n: Capa) { val s = m.edicion.sinVacias(); m.pon(s.copy(capas = s.capas + n)); sel = n.id }
    Column(Modifier.fillMaxWidth().padding(16.dp)) {
        Rotulo("Añadir encima"); val si = l.size < Capa.MAX && !m.ocupado
        Rejilla(listOf<Pair<String, () -> Unit>>("Otro filtro" to { anade(Capa.filtro()) }, "Foto" to foto, "Fuga de luz" to { anade(Capa.fuga()) }, "Polvo" to { anade(Capa.polvo()) }), 2) { (n, f), mo -> Box(mo.alpha(if (si) 1f else 0.4f)) { Opcion(n, false, Modifier.fillMaxWidth()) { if (si) f() } } }
        Texto(if (l.isEmpty()) "Cada capa va sobre la foto ya terminada, con su mezcla y su opacidad." else if (l.size >= Capa.MAX) "Ya hay cuatro capas, que es el máximo." else "La primera de la lista es la que queda más arriba.", 12f, D.apagado, lineas = 2, renglon = 17f, m = Modifier.padding(top = 10.dp))
    }
    l.reversed().forEach { q -> val on = q.id == sel
        Box(Modifier.fillMaxWidth().height(1.dp).background(D.linea))
        Row(Modifier.fillMaxWidth().height(52.dp).pulsa(true, if (on) D.bloque else Color.Transparent, esquina = 0.dp) { sel = if (on) null else q.id }.padding(start = 16.dp, end = 10.dp), Arrangement.spacedBy(10.dp), Alignment.CenterVertically) {
            MiniCapa(m, q, Modifier.size(36.dp).clip(RoundedCornerShape(4.dp)).alpha(if (q.ve) 1f else 0.4f)); Column(Modifier.weight(1f)) { Texto(q.titulo, 13f, if (q.ve) D.texto else D.apagado, FontWeight.SemiBold); Texto("${pct(q.op)}${if (q.clase == "dust") "" else " · " + (Capa.mezclas.firstOrNull { it.first == q.modo }?.second ?: "")}", 12f, D.apagado) }
            Sistema.Pista(if (q.ve) "Ocultar" else "Mostrar") { Box(Modifier.size(30.dp).pulsa { m.pon(m.edicion.conCapa(q.id) { it.copy(ve = !it.ve) }) }, Alignment.Center) { Icono(if (q.ve) "i-eye" else "i-eyeoff", 17.dp, D.suave) } }
            Sistema.Pista("Eliminar la capa") { Box(Modifier.size(30.dp).pulsa { m.pon(m.edicion.sinCapa(q.id)) }, Alignment.Center) { Icono("i-trash", 16.dp, D.suave) } }
        }
        if (on) Column(Modifier.fillMaxWidth().background(D.bloque).padding(start = 16.dp, end = 16.dp, bottom = 14.dp)) { ControlesCapa(m, q, l) }
    }
    Box(Modifier.fillMaxWidth().height(1.dp).background(D.linea)); Seccion("Doble exposición", t.isNotEmpty()) { DobleAncho(m, toma) { toma = it } }
}
@Composable private fun ColumnScope.ControlesCapa(m: Modelo, c: Capa, l: List<Capa>) {
    val id = c.id; fun con(f: (Capa) -> Capa) = m.edicion.conCapa(id, f)
    fun pon(f: (Capa) -> Capa) = m.pon(con(f))
    val fija = { m.fija() }
    when (c.clase) {
        "look" -> { val cs = listOf("vsco" to "VSCO", "film" to "Película", "trend" to "Tendencia", "look" to "Looks", "dream" to "Dream"); var cat by remember(id) { mutableStateOf(c.look?.let { x -> when { x.startsWith("fx:") -> 4; x.startsWith("look:film") -> 1; x.startsWith("look:trend") -> 2; x.startsWith("look:") -> 3; else -> 0 } } ?: 0) }
            Fichas(cs.map { it.second }, { it == cat }, Modifier.padding(bottom = 10.dp)) { cat = it }; val ps = remember(cat) { if (cat == 0) Datos.filtros else listaDe(cs[cat].first) }; val s = rememberLazyGridState(); LaunchedEffect(cat) { val i = ps.indexOfFirst { it.id == c.look }; s.scrollToItem(if (i > 3) i else 0) }
            Box(Modifier.fillMaxWidth().height(268.dp)) { LazyVerticalGrid(GridCells.Fixed(4), Modifier.fillMaxSize().padding(end = 8.dp), s, PaddingValues(3.dp), horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) { items(ps, key = { it.id }) { p -> val on = c.look == p.id; LaunchedEffect(p.id, m.ocupado) { if (!m.ocupado) m.mini(p.id) }
                Column(Modifier.toca { pon { it.copy(look = p.id) } }, Arrangement.spacedBy(4.dp)) { Box(Modifier.fillMaxWidth().aspectRatio(1f).aro(on, 1.dp)) { Box(Modifier.fillMaxSize().clip(RoundedCornerShape(4.dp)).background(if (p.colores.size > 1) Brush.linearGradient(p.colores.map { hex(it) }) else SolidColor(hex(p.colores[0])))) { m.minis[p.id]?.let { Image(it, null, Modifier.fillMaxSize(), contentScale = ContentScale.Crop) } } }; Texto(p.nombre, 11f, if (on) Color.White else D.suave) } } }
                Sistema.BarraScroll(s, Modifier.align(Alignment.CenterEnd)) } }
        "photo" -> { Barra("Tamaño", c.s, -2f, 2f, 0f, "${Math.round(2f.pow(c.s) * 100)}", 2f.pow(c.s) * 100, 1f, escribe = { v -> m.cambia(con { it.copy(s = (kotlin.math.ln(v.coerceIn(25f, 400f) / 100f) / kotlin.math.ln(2f))) }) }, fija = fija) { v -> m.cambia(con { it.copy(s = v) }) }
            BarraLibre(m, "Giro", c.giro, -180f, 180f, 0f, 1f, false, true, "°") { e, v -> e.conCapa(id) { it.copy(giro = v) } }
            Rejilla(listOf("Espejo" to c.fx, "B/N" to c.bn, "Centrar" to false), 3) { (n, on), mo -> Opcion(n, on, mo, 28.dp) { pon { when (n) { "Espejo" -> it.copy(fx = !it.fx); "B/N" -> it.copy(bn = !it.bn); else -> it.copy(s = 0f, giro = 0f, x = 0f, y = 0f) } } } }
            Texto("Arrástrala sobre la foto para moverla. Con el botón derecho se mueve la vista.", 12f, D.apagado, lineas = 2, renglon = 17f, m = Modifier.padding(top = 8.dp)) }
        "leak" -> { Fichas(fugas, { it == c.tipo }, Modifier.padding(vertical = 6.dp)) { k -> pon { it.copy(tipo = k) } }; Barra("Color", c.tono, 0f, 360f, 0f, "${Math.round(c.tono)}", c.tono, 1f, tonos, escribe = { v -> m.cambia(con { it.copy(tono = v.coerceIn(0f, 360f)) }) }, fija = fija) { v -> m.cambia(con { it.copy(tono = Math.round(v).toFloat()) }) } }
        else -> BarraLibre(m, "Cantidad", c.cantidad, 0f, 1f, 0.6f, 100f, false) { e, v -> e.conCapa(id) { it.copy(cantidad = v) } }
    }
    if (c.clase != "dust") Box(Modifier.padding(top = 10.dp, bottom = 4.dp)) { Rejilla(Capa.mezclas, 3, 4.dp) { (k, n), mo -> Opcion(n, c.modo == k, mo, 28.dp) { pon { it.copy(modo = k) } } } }
    BarraLibre(m, "Opacidad", c.op, 0f, 1f, 1f, 100f, false) { e, v -> e.conCapa(id) { it.copy(op = v) } }
    val k = l.indexOfFirst { it.id == id }; val azar = c.clase == "leak" || c.clase == "dust"
    if (azar || l.size > 1) Row(Modifier.padding(top = 6.dp), Arrangement.spacedBy(6.dp)) { if (azar) BotonTexto("Otra al azar", base = D.boton, alto = 28.dp) { pon { otra(it) } }; if (l.size > 1) { BotonTexto("Subir", base = D.boton, alto = 28.dp, si = k < l.size - 1) { m.pon(m.edicion.mueveCapa(id, true)) }; BotonTexto("Bajar", base = D.boton, alto = 28.dp, si = k > 0) { m.pon(m.edicion.mueveCapa(id, false)) } } }
}
@Composable private fun ColumnScope.DobleAncho(m: Modelo, idx: Int, sel: (Int) -> Unit) {
    val l = m.edicion.tomas; val mas = eligeFoto(m, true) { n -> m.pon(m.edicion.conToma(n)); sel(m.edicion.tomas.size - 1) }
    if (l.isEmpty()) { Texto("Otra foto expuesta encima de esta, como en un carrete que pasa dos veces por la cámara. Va antes del filtro.", 12f, D.apagado, lineas = 3, renglon = 17f, m = Modifier.padding(bottom = 10.dp)); BotonTexto("Elegir la otra foto", base = D.boton, si = !m.ocupado, f = mas); return }
    val k = idx.coerceIn(0, l.size - 1); val c = l[k]; fun pon(f: (Capa) -> Capa) = m.pon(m.edicion.conCapa(c.id, f))
    Rejilla(Capa.modos, 2, 4.dp) { (n, t), mo -> Opcion(t, l[0].modo == n, mo, 28.dp) { m.pon(m.edicion.conModo(n)) } }; Spacer(Modifier.height(8.dp))
    if (l.size > 1) Box(Modifier.padding(bottom = 6.dp)) { Rejilla(l.indices.toList(), 2, 4.dp) { i, mo -> Opcion("Toma ${i + 2}", i == k, mo, 28.dp) { sel(i) } } }
    BarraLibre(m, "Toma 1", l[0].bev, -2f, 2f, 0f, signo = true) { e, v -> e.conCapa(l[0].id) { it.copy(bev = v) } }; BarraLibre(m, "Toma ${k + 2}", c.ev, -2f, 2f, 0f, signo = true) { e, v -> e.conCapa(c.id) { it.copy(ev = v) } }
    Barra("Tamaño", c.s, -1f, 1f, 0f, "${Math.round(2f.pow(c.s) * 100)}", 2f.pow(c.s) * 100, 1f, escribe = { v -> m.cambia(m.edicion.conCapa(c.id) { it.copy(s = (kotlin.math.ln(v.coerceIn(50f, 200f) / 100f) / kotlin.math.ln(2f))) }) }, fija = { m.fija() }) { v -> m.cambia(m.edicion.conCapa(c.id) { it.copy(s = v) }) }
    Rejilla(listOf("Film swap" to false, "Centrar" to false, "B/N" to c.bn), 3, 4.dp) { (n, on), mo -> Opcion(n, on, mo, 28.dp) { pon { when (n) { "Film swap" -> desplaza(it); "B/N" -> it.copy(bn = !it.bn); else -> it.copy(s = 0f, giro = 0f, x = 0f, y = 0f) } } } }
    Row(Modifier.padding(top = 8.dp), Arrangement.spacedBy(6.dp)) { if (l.size < 2) BotonTexto("Añadir 3.ª toma", base = D.boton, alto = 28.dp, si = !m.ocupado, f = mas); BotonTexto("Quitar la toma ${k + 2}", color = D.suave, alto = 28.dp) { m.pon(m.edicion.sinToma(c.id)); sel(0) } }
    Texto("Arrastra sobre la foto para mover la toma.", 12f, D.apagado, m = Modifier.padding(top = 6.dp))
}
@Composable fun PincelAncho(m: Modelo) = Column(Modifier.fillMaxWidth().padding(16.dp)) {
    DisposableEffect(m) { m.abrePincel(); onDispose { m.cierraPincel() } }
    Rotulo("Qué hace"); Rejilla(listOf(true to "Subexponer", false to "Sobreexponer"), 2) { (v, t), mo -> Opcion(t, m.pincelOscurece == v, mo) { m.pincelOscurece = v } }
    Spacer(Modifier.height(14.dp)); val x = m.pincelTam; Barra("Tamaño", x, 0f, 1f, 0.55f, "%.1f".format(java.util.Locale.ROOT, x * 12).replace('.', ','), x * 12, 0.1f, escribe = { m.pincelTam = (it / 12).coerceIn(0f, 1f) }, fija = {}) { m.pincelTam = it }
    Texto("Cada pasada cambia un poco: repite para que se note más. El botón izquierdo pinta, el derecho mueve la foto y la rueda la amplía. Ctrl+Z quita el último trazo.", 12f, D.apagado, lineas = 5, renglon = 18f, m = Modifier.padding(vertical = 12.dp))
    BotonTexto("Quitar todo lo pintado", base = D.boton, si = m.hayTrazos) { m.borraTrazos() }
}

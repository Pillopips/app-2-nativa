package com.pillopips.editor2

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.gestures.calculateCentroid
import androidx.compose.foundation.gestures.calculatePan
import androidx.compose.foundation.gestures.calculateZoom
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.key.Key
import androidx.compose.ui.input.pointer.PointerEventType
import androidx.compose.ui.input.pointer.PointerIcon
import androidx.compose.ui.input.pointer.PointerType
import androidx.compose.ui.input.pointer.isPrimaryPressed
import androidx.compose.ui.input.pointer.pointerHoverIcon
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.layout.onSizeChanged
import androidx.compose.ui.text.input.TextFieldValue
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.withTimeoutOrNull

/** Lo que se abre en «modo herramienta»: sus controles, con ✕ · nombre · ✓. */
class Foco(val titulo: String, val tipo: String, val ids: List<String>, val pieza: Pieza? = null, val capa: String? = null)

@Composable fun PantallaEditor(m: Modelo, ancha: Boolean, sal: () -> Unit) {
    var zona by remember { mutableStateOf("pre") }; var cat by remember { mutableStateOf("all") }; var fx by remember { mutableStateOf("fx") }; var foco by remember { mutableStateOf<Foco?>(null) }; var marca by remember { mutableStateOf(0) }; var hoja by remember { mutableStateOf("") }; var nombre by remember { mutableStateOf(TextFieldValue("")) }
    fun abre(f: Foco) { marca = m.marca(); foco = f; if (f.tipo == "crop") m.recorta(true); if (f.tipo == "borders" && m.edicion.ve("frStyle") < 0.5f) m.cambia(m.edicion.con(mapOf("frStyle" to 1f, "frFit" to 2f, "frHue" to 40f, "frSat" to 0f, "frLum" to 1f))) }
    fun cierraFoco(guarda: Boolean) { if (guarda) m.fija() else m.vuelve(marca); if (foco?.tipo == "crop") m.recorta(false); foco = null; val s = m.edicion.sinVacias(); if (s != m.edicion) m.pon(s) }
    /** Primero se abre y luego se añade: así ✕ deshace también el haberla añadido. */
    fun anade(c: Capa) { if (m.edicion.encima.size >= Capa.MAX) return; hoja = ""; abre(Foco(c.nombre, "capa", emptyList(), capa = c.id)); m.pon(m.edicion.copy(capas = m.edicion.capas + c)) }
    val fotoCapa = eligeFoto(m, false) { anade(Capa.foto(it)) }
    fun sale(guarda: Boolean) { m.cierra(guarda); sal() }
    fun intentaSalir() { if (m.hayCambios) hoja = "salir" else sale(true) }
    LaunchedEffect(ancha) { if (ancha && foco != null) cierraFoco(true) }
    Sistema.Atras(true) { if (hoja.isNotEmpty()) hoja = "" else if (foco != null) cierraFoco(false) else intentaSalir() }
    val cam = remember { Camara() }
    DisposableEffect(Unit) { val f: (String) -> Unit = { t -> when (t) { "deshacer" -> m.deshace(); "rehacer" -> m.rehace(); "guardar" -> if (!m.ocupado && m.error == null) hoja = "guardar"; "comparar" -> m.comparando = true; "soltar" -> m.comparando = false; "mas" -> cam.amplia(1.4f); "menos" -> cam.amplia(1 / 1.4f); "ajusta" -> cam.ajusta() } }; Sistema.teclas = f; onDispose { if (Sistema.teclas === f) Sistema.teclas = {} } }

    @Composable fun panel(m2: Modifier) = Column(m2) {
        val f = foco
        if (f != null) PanelFoco(m, f, marca, { cierraFoco(false) }, { cierraFoco(true) }) else {
            Column(Modifier.fillMaxWidth().height(134.dp)) { when (zona) {
                "pre" -> { Row(verticalAlignment = Alignment.CenterVertically) { Pestanas(buildList { add("all" to "Todos"); if (Estudio.favoritos.isNotEmpty()) add("fav" to "Favoritos"); if (Estudio.usos.isNotEmpty()) add("used" to "Más usados"); add("real" to "Copias"); add("vsco" to "VSCO"); add("film" to "Película"); add("trend" to "Tendencia"); add("look" to "Looks") }, cat, Modifier.weight(1f).padding(horizontal = 6.dp)) { cat = it }; BotonFavorito(m) }; Tira(m, listaDe(cat)) { abre(Foco(it, "strength", emptyList())) } }
                "tools" -> { val hs = Estudio.herramientas; FilaPiezas(hs.map { h -> Triple(h.icono, h.nombre, when (h.id) { "crop" -> !m.edicion.geo.recta; "curves" -> m.edicion.curvas.any { it != RECTA }; "borders" -> m.edicion.conMarco; "luna" -> m.edicion.conLuna; "double" -> m.edicion.tomas.isNotEmpty(); "brush" -> m.hayTrazos; else -> m.edicion.tocado(h.ajustes) }) }) { i -> val h = hs[i]; abre(Foco(h.nombre, when (h.id) { "crop", "curves", "hsl", "split", "borders", "luna", "double", "brush" -> h.id; "grainT" -> "grain"; else -> "" }, h.ajustes)) } }
                "fx" -> { Row(verticalAlignment = Alignment.CenterVertically) { Pestanas(listOf("fx" to "Efectos", "dream" to "Dream", "layers" to "Capas", "dz" to "Piezas de Dream"), fx, Modifier.weight(1f).padding(horizontal = 6.dp)) { fx = it }; if (fx == "dream") BotonFavorito(m) }
                    if (fx == "dream") Tira(m, Datos.dream) { abre(Foco(it, "strength", emptyList())) } else if (fx == "layers") FilaCapas(m, { hoja = "capa" }) { c -> abre(Foco(if (c.clase == "look") "Filtro" else c.nombre, "capa", emptyList(), capa = c.id)) } else { val ps = if (fx == "fx") Datos.efectos else Datos.piezasDream; FilaPiezas(ps.map { p -> Triple(p.icono, p.nombre, m.edicion.tocado(p.items.map { it.id })) }) { i -> val p = ps[i]; abre(Foco(p.nombre, "", p.items.map { it.id } + listOfNotNull(p.opciones?.id, p.semilla), p)) } } }
                else -> FilaLarga(Modifier.fillMaxSize().padding(horizontal = 14.dp), 8.dp) { Box(Modifier.size(84.dp, 92.dp).clip(RoundedCornerShape(3.dp)).border(1.3.dp, C.apagado, RoundedCornerShape(3.dp)).toca { hoja = "formula" }, Alignment.Center) { Column(horizontalAlignment = Alignment.CenterHorizontally) { Icono("i-plus", 26.dp, C.suave); Texto("Nueva", 11f, C.suave) } }
                    Estudio.formulas.forEach { q -> Box(Modifier.size(84.dp, 92.dp).clip(RoundedCornerShape(3.dp)).background(C.alto2).toca { m.pon(q.edicion.para(m.edicion)) }, Alignment.Center) { Texto(q.nombre, 12f, peso = FontWeight.SemiBold, lineas = 3, centro = true, m = Modifier.padding(6.dp)); Box(Modifier.align(Alignment.TopEnd).toca { Estudio.formulas.remove(q); Estudio.guardaPrefs() }.padding(5.dp)) { Icono("i-x", 13.dp, C.apagado, 2f) } } } }
            } }
            Row(Modifier.fillMaxWidth().height(54.dp)) {
                val e = m.edicion; val dr = e.filtro?.startsWith("fx:") == true
                @Composable fun nav(k: String, ic: String, t: String, dot: Boolean, f2: () -> Unit) { val on = k == zona; Column(Modifier.weight(1f).fillMaxHeight().toca(f = f2), Arrangement.Center, Alignment.CenterHorizontally) { Box { Icono(ic, 23.dp, if (on) Color.White else C.barra, 1.5f); if (dot) Box(Modifier.align(Alignment.TopEnd).offset(6.dp, (-2).dp).size(5.dp).clip(CircleShape).background(Color.White)) }; Texto(t, 10f, if (on) Color.White else C.barra, if (on) FontWeight.SemiBold else FontWeight.Normal, Modifier.padding(top = 3.dp)) } }
                nav("pre", "i-filters", "Preajustes", e.filtro != null && !dr) { zona = "pre" }; nav("tools", "i-adjust", "Herramientas", e.tocado(Datos.herramientas.flatMap { it.ajustes }) || !e.geo.recta || e.conLuna || m.hayTrazos || e.tomas.isNotEmpty() || e.curvas.any { it != RECTA }) { zona = "tools" }
                nav("fx", "i-fx", "Efectos", dr || e.encima.isNotEmpty() || e.tocado((Datos.efectos + Datos.piezasDream).flatMap { p -> p.items.map { it.id } })) { zona = "fx" }; nav("form", "i-bookmark", "Fórmulas", false) { zona = "form" }; nav("mas", "i-more", "Más", false) { hoja = "mas" }
            }
        }
    }
    @Composable fun arriba() = Box(Modifier.fillMaxWidth().height(48.dp).padding(horizontal = 4.dp)) {
        Boton("i-x", 26.dp) { intentaSalir() }; Row(Modifier.align(Alignment.Center), Arrangement.spacedBy(18.dp)) { Boton("i-undo", si = m.puedeDeshacer) { m.deshace() }; Boton("i-redo", si = m.puedeRehacer) { m.rehace() } }
        Box(Modifier.align(Alignment.CenterEnd).height(44.dp).toca(!m.ocupado && m.error == null) { hoja = "guardar" }.padding(horizontal = 12.dp), Alignment.Center) { Texto("Siguiente", 15f, peso = FontWeight.SemiBold) }
    }
    if (ancha) EditorAncho(m, cam, { hoja = it }) { intentaSalir() }
    else BoxWithConstraints(Modifier.fillMaxSize().safeDrawingPadding()) {
        // en una tableta tumbada los controles van a la derecha; en vertical (y en el PC con la ventana estrecha), abajo, como en el iPhone
        if (!Sistema.escritorio && maxWidth > maxHeight && maxWidth > 900.dp) Row { Lienzo(m, Modifier.weight(1f).fillMaxHeight()); Column(Modifier.width(430.dp).fillMaxHeight().background(Color(0xff101012))) { arriba(); if (foco == null) { Row(Modifier.fillMaxWidth().weight(1f)) {}; panel(Modifier) } else panel(Modifier.weight(1f)) } }
        else Column { if (foco == null) arriba(); Lienzo(m, Modifier.weight(1f).fillMaxWidth()); panel(Modifier) }
    }
    when (hoja) {
        "salir" -> Hoja({ hoja = "" }) { Texto("¿Guardar los cambios?", 17f, peso = FontWeight.Bold); Texto("Si los descartas, la foto se queda como estaba antes de entrar a editar.", 13f, C.apagado, lineas = 3, m = Modifier.padding(vertical = 10.dp)); FilaHoja("i-check", "Guardar borrador") { sale(true) }; FilaHoja("i-trash", "Descartar cambios", rojo = true) { sale(false) } }
        "mas" -> Hoja({ hoja = "" }) { Texto("Más", 17f, peso = FontWeight.Bold); FilaHoja("i-hist", "Historial", "Lo que has cambiado en esta foto") { hoja = "historial" }; FilaHoja("i-menu", "Organizar barra de herramientas", "Herramientas, preajustes favoritos y fórmulas") { hoja = "organizar" }; FilaHoja("t-dial", "Medir la velocidad", "Para ver cómo va el motor en este aparato") { hoja = ""; Medida.empieza(m); hoja = "medida" }; FilaHoja("i-reset", "Restablecer todo", rojo = true) { m.restablece(); hoja = "" } }
        "historial" -> Hoja({ hoja = "" }) { HojaHistorial(m) }
        "organizar" -> Hoja({ hoja = "" }) { Organizar(ancha) }
        "capa" -> HojaCapa({ hoja = "" }, fotoCapa) { anade(it) }
        "medida" -> Hoja({ hoja = "" }) { Texto("Velocidad", 17f, peso = FontWeight.Bold); Texto(Medida.texto.ifEmpty { "Midiendo… (medio minuto)" }, 13f, C.suave, lineas = 30, m = Modifier.padding(vertical = 12.dp)) }
        "formula" -> Hoja({ hoja = "" }) { val foco = remember { FocusRequester() }; LaunchedEffect(Unit) { nombre = TextFieldValue(""); if (Sistema.escritorio) foco.requestFocus() }
            fun guarda() { if (nombre.text.isNotBlank()) { Estudio.formulas.add(0, Formula(nombre.text.trim(), m.edicion.para(Edicion()))); Estudio.guardaPrefs(); hoja = "" } }
            Texto("Nueva fórmula", 17f, peso = FontWeight.Bold); Texto("Guarda todos los ajustes de esta foto para aplicarlos a otras.", 13f, C.apagado, lineas = 2, m = Modifier.padding(vertical = 10.dp)); Campo(nombre, Modifier.fillMaxWidth().height(46.dp).clip(RoundedCornerShape(8.dp)).background(C.alto2).padding(horizontal = 14.dp), "Nombre", foco = foco, tecla = { k, _ -> if (k == Key.Enter || k == Key.NumPadEnter) { guarda(); true } else false }) { nombre = it }; Spacer(Modifier.height(14.dp))
            BotonGrande("Guardar", true, Modifier.fillMaxWidth(), nombre.text.isNotBlank()) { guarda() } }
        "guardar" -> Hoja({ hoja = "" }) {
            var png by remember { mutableStateOf(false) }; var cal by remember { mutableStateOf(1) }; Texto("Guardar y compartir", 18f, peso = FontWeight.Bold); Texto("Formato", 13f, C.suave, FontWeight.SemiBold, Modifier.padding(top = 18.dp, bottom = 8.dp)); Segmentos(listOf("JPG", "PNG"), if (png) 1 else 0) { png = it == 1 }
            Texto(if (png) "Sin pérdida; ocupa bastante más." else "Se ve igual en todas partes y ocupa poco.", 12f, C.apagado, m = Modifier.padding(top = 8.dp)); if (!png) { Texto("Calidad", 13f, C.suave, FontWeight.SemiBold, Modifier.padding(top = 16.dp, bottom = 8.dp)); Segmentos(listOf("Media", "Alta", "Máxima"), cal) { cal = it } }
            Row(Modifier.padding(top = 20.dp), Arrangement.spacedBy(10.dp)) { val q = listOf(85, 95, 100)[cal]
                BotonGrande(Sistema.compartirTexto, false, Modifier.weight(1f)) { hoja = ""; m.exporta(png, q) { b, n -> m.aviso = Sistema.comparte(b, n) } }; BotonGrande(Sistema.guardarTexto, true, Modifier.weight(1f)) { hoja = ""; Estudio.cuentaUso(m.edicion.filtro); m.exporta(png, q) { b, n -> m.aviso = Sistema.guarda(b, n) } } }
            Box(Modifier.fillMaxWidth().height(48.dp).toca { sale(true) }, Alignment.Center) { Texto("Guardar borrador y volver al Estudio", 13.5f, C.apagado, FontWeight.SemiBold) }
        }
    }
}

@Composable fun BotonFavorito(m: Modelo) { val f = m.edicion.filtro; val on = f != null && f in Estudio.favoritos; Box(Modifier.size(48.dp, 32.dp).toca(f != null) { f?.let { Estudio.favorito(it); m.aviso = if (on) "Quitado de favoritos" else "Añadido a favoritos" } }, Alignment.Center) { Estrella(on, 20.dp, if (f == null) C.tenue else if (on) Color.White else C.suave) } }

fun listaDe(c: String): List<Preajuste> = when (c) { "fav" -> Estudio.favoritos.mapNotNull { Datos.todos[it] }; "used" -> Estudio.masUsados; "real" -> Datos.filtros.filter { it.grupo == "Copias exactas" }; "vsco" -> Datos.filtros.filter { it.grupo != "Copias exactas" }; "film" -> Datos.pelicula; "trend" -> Datos.tendencia; "look" -> Datos.looks; "dream" -> Datos.dream; else -> Datos.filtros + Datos.pelicula + Datos.tendencia + Datos.looks }.filter { !it.viejo }

/** La tira de preajustes: la foto con cada filtro y su nombre debajo. Tocar el que ya está puesto abre su intensidad. */
@Composable private fun Tira(m: Modelo, l: List<Preajuste>, ajusta: (String) -> Unit) {
    val s = rememberLazyListState(); val e = m.edicion
    LazyRow(Modifier.fillMaxSize().rueda(s), s, PaddingValues(horizontal = 12.dp), horizontalArrangement = Arrangement.spacedBy(6.dp), verticalAlignment = Alignment.CenterVertically) {
        item("") { Ficha(m, "", "Ninguno", listOf("#3a3a40"), e.filtro == null) { m.pon(e.conFiltro(null)) } }
        items(l, key = { it.id }) { p -> val on = e.filtro == p.id; Ficha(m, p.id, p.nombre, p.colores, on, p.id in Estudio.favoritos) { if (on) ajusta(p.nombre) else m.pon(e.conFiltro(p.id)) } }
    }
}
/** La misma tira, para elegir el filtro de una capa. */
@Composable fun TiraCapa(m: Modelo, l: List<Preajuste>, sel: String?, f: (String) -> Unit) { val s = rememberLazyListState(maxOf(0, l.indexOfFirst { it.id == sel } - 1)); LazyRow(Modifier.fillMaxSize().rueda(s), s, horizontalArrangement = Arrangement.spacedBy(6.dp), verticalAlignment = Alignment.CenterVertically) { items(l, key = { it.id }) { p -> Ficha(m, p.id, p.nombre, p.colores, p.id == sel) { f(p.id) } } } }
@Composable private fun Ficha(m: Modelo, id: String, nombre: String, colores: List<String>, on: Boolean, fav: Boolean = false, f: () -> Unit) {
    LaunchedEffect(id, m.ocupado) { if (!m.ocupado) m.mini(id) }
    Column(Modifier.width(72.dp).clip(RoundedCornerShape(3.dp)).toca(f = f)) {
        Box(Modifier.size(72.dp).background(if (colores.size > 1) Brush.linearGradient(colores.map { hex(it) }) else SolidColor(hex(colores[0])))) {
            m.minis[id]?.let { Image(it, null, Modifier.fillMaxSize(), contentScale = ContentScale.Crop) }; if (on && id.isNotEmpty()) Box(Modifier.fillMaxSize().background(Color.Black.copy(alpha = 0.28f)), Alignment.Center) { Icono("i-adjust", 24.dp, Color.White, 1.8f) }
            if (fav) Box(Modifier.align(Alignment.TopEnd).padding(4.dp)) { Estrella(true, 11.dp, Color.White) }
        }
        val c = colores[0]; Box(Modifier.fillMaxWidth().height(23.dp).background(hex(c)).padding(horizontal = 3.dp), Alignment.Center) { val dos = " · " in nombre; Texto(nombre.replace(" · ", "\n"), if (dos) 8.5f else if (nombre.length > 10) 9f else 11f, if (luma(c) > 0.62f) Color.Black.copy(alpha = 0.85f) else Color.White, FontWeight.Bold, lineas = if (dos) 2 else 1, centro = true, renglon = if (dos) 10f else 0f) }
    }
}
@Composable private fun FilaPiezas(l: List<Triple<String, String, Boolean>>, f: (Int) -> Unit) = FilaLarga(Modifier.fillMaxSize().padding(horizontal = 8.dp), 2.dp) { l.forEachIndexed { i, (ic, n, on) -> Column(Modifier.width(78.dp).toca { f(i) }.padding(vertical = 10.dp), horizontalAlignment = Alignment.CenterHorizontally) { Box { Icono(ic, 28.dp, if (on) Color.White else C.suave, 1.35f); if (on) Box(Modifier.align(Alignment.TopEnd).offset(6.dp, (-3).dp).size(5.dp).clip(CircleShape).background(Color.White)) }; Texto(n, 10.5f, if (on) C.texto else C.apagado, if (on) FontWeight.Medium else FontWeight.Normal, Modifier.padding(top = 8.dp).height(30.dp), 2, true) } } }

/** Cuánto se ha ampliado la foto y hacia dónde se ha movido. */
class Camara { var z by mutableStateOf(1f); var o by mutableStateOf(Offset.Zero); var caja = Offset.Zero
    fun ajusta() { z = 1f; o = Offset.Zero }
    /** Amplía dejando quieto el punto `ce` (desde el centro). */
    fun amplia(k: Float, ce: Offset = Offset.Zero, pan: Offset = Offset.Zero) { val n = (z * k).coerceIn(1f, 8f); if (n <= 1.01f) ajusta() else { val q = (o - ce) * (n / z) + ce + pan; z = n; val x = caja.x * n / 2; val y = caja.y * n / 2; o = Offset(q.x.coerceIn(-x, x), q.y.coerceIn(-y, y)) } }
}
/** La foto: pellizco o rueda = ampliar, arrastrar = mover, dos toques = 250 % o ajustar. Con el dedo, mantener pulsado = ver la original. */
@Composable fun Lienzo(m: Modelo, mod: Modifier, cam: Camara = remember { Camara() }, aire: PaddingValues = PaddingValues(8.dp), raton: Boolean = false) {
    var visible by remember { mutableStateOf(false) }
    LaunchedEffect(m.aviso) { visible = m.aviso.isNotEmpty(); if (visible) { delay(if (m.aviso.startsWith("Prep")) 60000 else 3200); visible = false } }
    LaunchedEffect(m.recortando) { cam.ajusta() }; val aparte = rememberCoroutineScope()
    // con el pincel abierto, un dedo (o el botón izquierdo) pinta; con una capa de foto o una toma, la mueve. Dos dedos amplían y, en el PC, el botón derecho mueve la vista
    val dedo = if (m.pintando) 1 else if (m.capaAbierta != null) 2 else 0; var aro by remember { mutableStateOf<Offset?>(null) }
    LaunchedEffect(m.pincelTam) { if (dedo == 1) { aro = Offset(cam.caja.x / 2, cam.caja.y / 2); delay(800); aro = null } }
    Box(mod.clipToBounds().onSizeChanged { cam.caja = Offset(it.width.toFloat(), it.height.toFloat()) }.then(if (raton && cam.z > 1f) Modifier.pointerHoverIcon(PointerIcon.Hand) else Modifier).herramienta(m, cam, aire, dedo) { aro = it }.pointerInput(m.recortando, dedo) { if (!m.recortando && dedo == 0) awaitEachGesture {
        val d = awaitFirstDown(); val t0 = d.uptimeMillis; var movido = false; var comparando = false; var varios = false; var suma = Offset.Zero; val c0 = Offset(size.width / 2f, size.height / 2f)
        // con el control «Luna» abierto, un toque suelto la señala: para tocar con calma, la foto original tarda más en salir
        val pausa = if (m.lunaAbierta) 420L else 260L
        fun toque(p: Offset) { val iz = aire.calculateLeftPadding(LayoutDirection.Ltr).toPx(); val ar = aire.calculateTopPadding().toPx(); val w = size.width - iz - aire.calculateRightPadding(LayoutDirection.Ltr).toPx(); val h = size.height - ar - aire.calculateBottomPadding().toPx(); val fw = m.ancho.toFloat(); val fh = m.alto.toFloat(); val g = m.edicion.geo; val r = g.corte(fw, fh); val k = minOf(w / r.w, h / r.h)
            val q = (p - c0 - cam.o) / cam.z + c0 - Offset(iz + w / 2, ar + h / 2); val x = 0.5f + q.x / (r.w * k); val y = 0.5f + q.y / (r.h * k); if (x > 0f && x < 1f && y > 0f && y < 1f) { val (a, b) = g.aFoto(fw, fh, x, y); aparte.launch { m.tocaLuna(a, b) } } }
        while (true) {
            val e = if (!raton && !movido && !comparando) withTimeoutOrNull(pausa) { awaitPointerEvent() } else awaitPointerEvent()
            if (e == null) { comparando = true; m.comparando = true; continue }
            if (e.changes.none { it.pressed }) { if (comparando) m.comparando = false else if (!movido && !varios && e.changes.first().uptimeMillis - t0 < pausa) { val d2 = withTimeoutOrNull(240) { awaitFirstDown() }; if (d2 != null) { if (cam.z > 1.01f) cam.ajusta() else cam.amplia(2.5f, d2.position - c0) } else if (m.lunaAbierta && !m.ocupado) toque(d.position) }; break }
            if (e.changes.count { it.pressed } > 1) varios = true; val pan = e.calculatePan(); suma += pan; val zo = e.calculateZoom(); if (!comparando && (varios || pan.getDistance() > 6f || movido || (raton && cam.z > 1f && suma.getDistance() > if (m.lunaAbierta) 4f else 0f))) { movido = true
                if (varios || cam.z > 1.01f) cam.amplia(zo, if (varios) e.calculateCentroid() - c0 else Offset.Zero, pan); e.changes.forEach { it.consume() } }
        }
    } }.pointerInput(m.recortando) { if (!m.recortando) awaitPointerEventScope { while (true) { val e = awaitPointerEvent(); if (e.type == PointerEventType.Scroll) { val c = e.changes.first(); if (c.scrollDelta.y != 0f) cam.amplia(if (c.scrollDelta.y < 0) 1.15f else 1 / 1.15f, c.position - Offset(size.width / 2f, size.height / 2f)); c.consume() } } } }, Alignment.Center) {
        Box(Modifier.fillMaxSize().graphicsLayer { scaleX = cam.z; scaleY = cam.z; translationX = cam.o.x; translationY = cam.o.y }.padding(if (m.recortando && !raton) PaddingValues(18.dp) else aire), Alignment.Center) {
            (if (m.comparando) m.original else m.vista ?: if (m.recortando) null else m.original)?.let { Image(it, null, Modifier.fillMaxSize(), contentScale = ContentScale.Fit) }
            if (m.recortando && !m.ocupado) MarcoRecorte(m)
            m.marcaLuna?.let { if (m.lunaAbierta) AroLuna(m, it, cam.z) }
        }
        aro?.let { if (dedo == 1) AroPincel(m, cam, aire, it) }
        m.error?.let { Texto("No se puede abrir la foto.\n$it", 14f, C.suave, lineas = 6, centro = true, m = Modifier.padding(30.dp)) }
        if (m.ocupado) Gira()
        if (visible) Box(Modifier.align(Alignment.BottomCenter).padding(bottom = if (raton) 40.dp else 18.dp).clip(CircleShape).background(Color.Black.copy(alpha = 0.7f)).padding(horizontal = 14.dp, vertical = 7.dp)) { Texto(m.aviso, 12f, C.suave, FontWeight.Medium, lineas = 2) }
    }
}

/** Dónde se ve la foto dentro del lienzo, sin ampliar: centro y tamaño. */
private class Encaje(val c: Offset, val w: Float, val h: Float)
private fun encaje(m: Modelo, caja: Offset, iz: Float, ar: Float, de: Float, ab: Float): Encaje? { val v = m.vista ?: return null; val w = caja.x - iz - de; val h = caja.y - ar - ab; if (w < 1f || h < 1f) return null; val k = minOf(w / v.width, h / v.height); return Encaje(Offset(iz + w / 2, ar + h / 2), v.width * k, v.height * k) }
/** Qué parte del lienzo ocupa la foto cuando lleva marco (a lo ancho y a lo alto). */
private fun parte(e: Edicion, fw: Float, fh: Float): Pair<Float, Float> {
    if (!e.conMarco) return 1f to 1f; val r = e.geo.corte(fw, fh); val t = minOf(r.w, r.h) * (0.012f + 0.2f * e.ve("frThick")); val (x, a, b) = when (Math.round(e.ve("frStyle"))) { 2 -> Triple(0.85f, 0.85f, 2.89f); 3 -> Triple(1.7f, 1.7f, 1.7f); 4 -> Triple(1.1f, 1.1f, 3.6f); 5 -> Triple(1.3f, 1.3f, 1.3f); 6 -> Triple(1.25f, 1.25f, 1.25f); 7 -> Triple(1f, 1f, 1.9f); 9 -> if (r.h > r.w) Triple(1.9f, 0.35f, 0.35f) else Triple(0.35f, 1.9f, 1.9f); else -> Triple(1f, 1f, 1f) }
    if (e.ve("frFit") <= 0.5f) { val s = minOf((r.w - 2 * x * t) / r.w, (r.h - (a + b) * t) / r.h).coerceAtLeast(0.05f); return s to s }; var cw = r.w + 2 * x * t; var ch = r.h + (a + b) * t; if (e.ve("frFit") > 1.5f) { cw = maxOf(cw, ch); ch = cw }; return r.w / cw to r.h / ch
}
/** Pintar o mover una capa sobre la foto. `dedo`: 0 nada, 1 pincel, 2 mover. `aro` = dónde se enseña el círculo del pincel. */
private fun Modifier.herramienta(m: Modelo, cam: Camara, aire: PaddingValues, dedo: Int, aro: (Offset?) -> Unit) = if (dedo == 0) this else pointerInput(dedo, m) {
    val iz = aire.calculateLeftPadding(LayoutDirection.Ltr).toPx(); val de = aire.calculateRightPadding(LayoutDirection.Ltr).toPx(); val ar = aire.calculateTopPadding().toPx(); val ab = aire.calculateBottomPadding().toPx()
    fun en(): Encaje? = encaje(m, Offset(size.width.toFloat(), size.height.toFloat()), iz, ar, de, ab)
    /** Un punto del lienzo en la foto que se ve (de 0 a 1). */
    fun punto(p: Offset): Offset? { val q = en() ?: return null; val c0 = Offset(size.width / 2f, size.height / 2f); val o = (p - c0 - cam.o) / cam.z + c0 - q.c; return Offset(0.5f + o.x / q.w, 0.5f + o.y / q.h) }
    awaitPointerEventScope { while (true) {
        val e = awaitPointerEvent(); val c = e.changes.first(); val raton = c.type == PointerType.Mouse
        if (raton && !c.pressed) { if (dedo == 1) aro(if (e.type == PointerEventType.Exit) null else c.position); continue }
        if (!c.pressed || c.previousPressed && !raton) continue
        // botón derecho o la rueda apretada: mover la vista
        if (raton && !e.buttons.isPrimaryPressed) { if (e.type == PointerEventType.Move) cam.amplia(1f, Offset.Zero, c.position - c.previousPosition); c.consume(); continue }
        if (e.type != PointerEventType.Press || m.ocupado) continue
        val t0 = c.uptimeMillis; val p0 = punto(c.position) ?: continue; val dentro = p0.x in 0f..1f && p0.y in 0f..1f; val id = m.capaAbierta; val capa = m.edicion.capa(id); var suma = Offset.Zero; var varios = false; var pinta = dedo == 1 && dentro; var movida = false
        if (pinta) { m.trazoEmpieza(p0.x, p0.y); aro(c.position) }; c.consume()
        while (true) {
            val x = awaitPointerEvent(); val y = x.changes.firstOrNull { it.id == c.id }
            if (x.changes.none { it.pressed } || (raton && !x.buttons.isPrimaryPressed)) { if (pinta) m.trazoAcaba(); if (movida) m.fija(); x.changes.forEach { it.consume() }; break }
            if (!varios && x.changes.count { it.pressed } > 1) { varios = true; if (pinta) { if (x.changes.first().uptimeMillis - t0 < 350) m.trazoCancela() else m.trazoAcaba(); pinta = false }; aro(null) }
            if (varios) cam.amplia(x.calculateZoom(), x.calculateCentroid() - Offset(size.width / 2f, size.height / 2f), x.calculatePan())
            else if (y != null && y.position != y.previousPosition) {
                if (dedo == 1) aro(y.position); if (pinta) punto(y.position)?.let { m.trazoSigue(it.x, it.y) }
                if (dedo == 2 && capa != null && id != null) { suma += y.position - y.previousPosition; val q = en(); if (q != null && (movida || suma.getDistance() > 4f)) { movida = true; val (px, py) = parte(m.edicion, m.ancho.toFloat(), m.alto.toFloat()); m.cambia(m.edicion.conCapa(id) { it.copy(x = capa.x + suma.x / (q.w * px * cam.z), y = capa.y - suma.y / (q.h * py * cam.z)) }) } }
            }
            x.changes.forEach { it.consume() }
        }
        if (!raton) aro(null)
    } }
}
/** El círculo del pincel, a su tamaño de verdad. */
@Composable private fun AroPincel(m: Modelo, cam: Camara, aire: PaddingValues, p: Offset) = androidx.compose.foundation.Canvas(Modifier.fillMaxSize()) {
    val q = encaje(m, Offset(size.width, size.height), aire.calculateLeftPadding(LayoutDirection.Ltr).toPx(), aire.calculateTopPadding().toPx(), aire.calculateRightPadding(LayoutDirection.Ltr).toPx(), aire.calculateBottomPadding().toPx()) ?: return@Canvas
    val r = 0.075f * Math.pow(3.2, m.pincelTam.toDouble()).toFloat() * maxOf(q.w, q.h) * cam.z / 2; drawCircle(Color.Black.copy(alpha = 0.35f), r, p, style = androidx.compose.ui.graphics.drawscope.Stroke(3.dp.toPx())); drawCircle(Color.White.copy(alpha = 0.9f), r, p, style = androidx.compose.ui.graphics.drawscope.Stroke(1.3.dp.toPx()))
}

/** Marco de recorte: se arrastra por dentro para moverlo y por las esquinas para cambiar su tamaño. */
@Composable private fun MarcoRecorte(m: Modelo) = androidx.compose.foundation.Canvas(Modifier.fillMaxSize().pointerInput(Unit) { awaitEachGesture {
    val d = awaitFirstDown(); d.consume(); val fw = m.ancho.toFloat(); val fh = m.alto.toFloat(); val g0 = m.edicion.geo; val (mw, mh) = g0.marco(fw, fh); val k = minOf(size.width / mw, size.height / mh); val a = g0.corte(fw, fh); val c = Offset(size.width / 2f, size.height / 2f)
    var sx = 0; var sy = 0; var mejor = 40.dp.toPx(); for (x in listOf(-1, 1)) for (y in listOf(-1, 1)) { val q = (c + Offset(a.ox + x * a.w / 2, a.oy + y * a.h / 2) * k - d.position).getDistance(); if (q < mejor) { mejor = q; sx = x; sy = y } }
    while (true) { val e = awaitPointerEvent().changes.firstOrNull { it.id == d.id } ?: break; e.consume(); if (!e.pressed) { m.fija(); break }; val t = (e.position - d.position) / k; val g = m.edicion.geo; m.cambia(m.edicion.copy(geo = g.con(if (sx == 0) g.mueve(fw, fh, a, t.x, t.y) else g.estira(fw, fh, a, sx, sy, t.x, t.y)))) }
} }) {
    val g = m.edicion.geo; val fw = m.ancho.toFloat(); val fh = m.alto.toFloat(); val (mw, mh) = g.marco(fw, fh); val k = minOf(size.width / mw, size.height / mh); val r = g.corte(fw, fh); val x0 = size.width / 2 + (r.ox - r.w / 2) * k; val y0 = size.height / 2 + (r.oy - r.h / 2) * k; val w = r.w * k; val h = r.h * k; val s = Color.Black.copy(alpha = 0.55f); val gx = (size.width - mw * k) / 2; val gy = (size.height - mh * k) / 2
    drawRect(s, Offset(gx, gy), androidx.compose.ui.geometry.Size(mw * k, maxOf(0f, y0 - gy))); drawRect(s, Offset(gx, y0 + h), androidx.compose.ui.geometry.Size(mw * k, maxOf(0f, size.height - gy - y0 - h))); drawRect(s, Offset(gx, y0), androidx.compose.ui.geometry.Size(maxOf(0f, x0 - gx), h)); drawRect(s, Offset(x0 + w, y0), androidx.compose.ui.geometry.Size(maxOf(0f, size.width - gx - x0 - w), h))
    for (i in 1..2) { drawLine(Color.White.copy(alpha = 0.35f), Offset(x0 + w * i / 3, y0), Offset(x0 + w * i / 3, y0 + h)); drawLine(Color.White.copy(alpha = 0.35f), Offset(x0, y0 + h * i / 3), Offset(x0 + w, y0 + h * i / 3)) }
    drawRect(Color.White, Offset(x0, y0), androidx.compose.ui.geometry.Size(w, h), style = androidx.compose.ui.graphics.drawscope.Stroke(1.dp.toPx())); val l = 16.dp.toPx(); val b = 3.dp.toPx()
    for (i in 0..1) for (j in 0..1) { val p = Offset(x0 + w * i, y0 + h * j); drawLine(Color.White, p, p + Offset(if (i == 0) l else -l, 0f), b); drawLine(Color.White, p, p + Offset(0f, if (j == 0) l else -l), b) }
}

package com.pillopips.editor2

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.hoverable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsHoveredAsState
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.GridItemSpan
import androidx.compose.foundation.lazy.grid.LazyGridState
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.input.key.Key
import androidx.compose.ui.input.pointer.isCtrlPressed
import androidx.compose.ui.input.pointer.isMetaPressed
import androidx.compose.ui.input.pointer.isShiftPressed
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.layout.boundsInRoot
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.layout.positionInRoot
import androidx.compose.ui.text.TextRange
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.TextFieldValue
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.dp
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

/** Cómo está la galería: qué carpeta se ve, lo elegido y lo que se arrastra. Se conserva al entrar y salir del editor. */
class Mesa(val ambito: CoroutineScope) {
    /** «*» todas, «!» editadas, «-» sin carpeta, «c:Nombre» una carpeta. */
    var ver by mutableStateOf("*"); private set
    var sel by mutableStateOf(setOf<String>()); var q by mutableStateOf(""); var ultima: String? = null; val rejilla = LazyGridState(); var aviso by mutableStateOf("")
    val carpeta get() = if (ver.startsWith("c:")) ver.drop(2) else null
    fun ve(v: String) { ver = v; sel = emptySet(); ultima = null }
    var lleva by mutableStateOf(setOf<String>()); var punto by mutableStateOf(Offset.Zero); val zonas = HashMap<String, Rect>()
    val encima get() = if (lleva.isEmpty()) null else zonas.entries.firstOrNull { it.value.contains(punto) }?.key
    fun mueve(ids: Set<String>, a: String) { val n = if (a == "-") null else a.removePrefix("c:"); Estudio.mueve(ids, n); sel = emptySet(); aviso = "${cuantas(ids.size)} en «${n ?: "Sin carpeta"}»" }
    fun cuantas(n: Int) = if (n == 1) "1 foto" else "$n fotos"
    /** Hay un trabajo con varias fotos en marcha; `para` lo deja en la foto por la que va. */
    var trabajando by mutableStateOf(false); private set
    private var parado = false; fun para() { parado = true }
    /** Trabajo con varias fotos, una detrás de otra, contando por dónde va. `fin` = lo que se hace al acabar, si no se ha parado y ha salido alguna. */
    fun porCada(l: List<FotoGuardada>, haciendo: String, hecho: (Int) -> String, fin: suspend () -> Unit = {}, f: (FotoGuardada) -> Unit) { if (trabajando || l.isEmpty()) return; trabajando = true; enMarcha++; parado = false
        ambito.launch { var ok = 0; var mal = 0; try { for ((i, x) in l.withIndex()) { if (parado) break; aviso = "$haciendo ${i + 1} de ${l.size}…"; if (withContext(Dispatchers.IO) { runCatching { f(x) }.isSuccess }) ok++ else mal++ }; aviso = listOfNotNull(hecho(ok), if (parado) "parado" else null, if (mal > 0) "$mal ${if (mal == 1) "ha" else "han"} fallado" else null).joinToString(" · "); if (!parado && ok > 0) fin() } finally { trabajando = false; enMarcha-- } } }
    /** Trabajos con varias fotos en marcha (guardar, pegar, importar): mientras haya alguno, el PC no se actualiza. */
    companion object { var enMarcha by mutableStateOf(0) }
}

@Composable fun EstudioAncho(e: Mesa, entra: (List<Entrada>) -> Unit, abre: (FotoGuardada) -> Unit) {
    val elige = Sistema.selector(entra); val eligeCarpeta = Sistema.selectorCarpeta { l -> if (l.isEmpty()) e.aviso = "En esa carpeta no hay fotos que se puedan abrir" else entra(l) }
    var nombra by remember { mutableStateOf<String?>(null) }; var hoja by remember { mutableStateOf("") }; val foco = remember { FocusRequester() }
    val l by remember { derivedStateOf { val q = e.q.trim(); Estudio.ordena(Estudio.fotos.filter { f -> (when (e.ver) { "*" -> true; "-" -> f.carpeta == null; "!" -> !f.limpia; else -> f.carpeta == e.carpeta }) && (q.isEmpty() || f.nombre.contains(q, true)) }, Estudio.orden) } }
    fun elegidas() = l.filter { it.id in e.sel }
    fun crea() { if (nombra == null) nombra = "" }
    fun edita() { elegidas().firstOrNull()?.let(abre) }
    Sistema.Atras(e.sel.isNotEmpty()) { e.sel = emptySet() }; Sistema.Atras(hoja.isNotEmpty()) { hoja = "" }
    LaunchedEffect(Unit) { Estudio.miraFechas() }
    LaunchedEffect(Estudio.orden, Estudio.tam) { delay(600); Estudio.guardaPrefs() }
    LaunchedEffect(e.aviso) { if (e.aviso.isNotEmpty()) { delay(if (e.aviso.endsWith("…")) 120_000 else 3500); e.aviso = "" } }
    DisposableEffect(Unit) { val f: (String) -> Unit = { t -> if (hoja.isEmpty()) when (t) { "importar" -> elige(); "carpeta" -> crea(); "todas" -> e.sel = l.map { it.id }.toSet(); "borrar" -> if (e.sel.isNotEmpty()) hoja = "borrar"; "abrir" -> edita(); "buscar" -> foco.requestFocus(); "guardar" -> if (e.sel.isNotEmpty() && !e.trabajando) hoja = "guardar" } }; Sistema.teclas = f; onDispose { if (Sistema.teclas === f) Sistema.teclas = {} } }

    Box(Modifier.fillMaxSize().background(D.fondo)) {
        Column {
            Row(Modifier.fillMaxWidth().height(52.dp).background(D.panel).padding(horizontal = 14.dp), Arrangement.spacedBy(14.dp), Alignment.CenterVertically) {
                Texto("Estudio", 15f, D.texto, FontWeight.SemiBold, Modifier.weight(1f)); Buscador(e.q, "Buscar por nombre", Modifier.width(260.dp), foco) { e.q = it }
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) { Texto("Ordenar", 13f, D.apagado); val o = listOf("nuevas" to "Últimas añadidas", "fecha" to "Fecha de la foto", "nombre" to "Nombre", "editadas" to "Editadas primero", "carpeta" to "Por carpetas"); Desplegable((o.firstOrNull { it.first == Estudio.orden } ?: o[0]).second, o, Estudio.orden) { Estudio.orden = it } }
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) { Texto("Tamaño", 13f, D.apagado); Tirador(Estudio.tam, 130f, 300f, Modifier.width(96.dp)) { Estudio.tam = it } }
                Sistema.Pista("Importar fotos (Ctrl+O)") { BotonBlanco("Importar fotos", f = elige) }
            }
            Box(Modifier.fillMaxWidth().height(1.dp).background(D.linea))
            Row(Modifier.weight(1f)) {
                Carpetas(e, nombra, { nombra = it }, { crea() }, eligeCarpeta) { hoja = "info" }
                Box(Modifier.width(1.dp).fillMaxHeight().background(D.linea))
                Column(Modifier.weight(1f).fillMaxHeight()) {
                    if (e.sel.isNotEmpty()) Elegidas(e, elegidas(), { edita() }, { hoja = it }) { crea() }
                    Galeria(e, l, elige, abre)
                }
            }
        }
        if (e.aviso.isNotEmpty()) Box(Modifier.align(Alignment.BottomCenter).padding(bottom = 22.dp).clip(CircleShape).background(D.puesto).border(1.dp, D.pista, CircleShape).padding(horizontal = 16.dp, vertical = 9.dp)) { Texto(e.aviso, 13f) }
        Llevando(e)
    }
    when (hoja) {
        "borrar" -> { val n = e.sel.size; Hoja({ hoja = "" }) { Texto(if (n == 1) "¿Eliminar esta foto del Estudio?" else "¿Eliminar $n fotos del Estudio?", 17f, peso = FontWeight.Bold); Texto("Se pierde su edición. Los archivos que tienes en tu PC no se tocan.", 13f, D.apagado, lineas = 3, m = Modifier.padding(top = 10.dp, bottom = 20.dp))
            Row(Modifier.fillMaxWidth(), Arrangement.spacedBy(8.dp, Alignment.End)) { BotonTexto("Cancelar") { hoja = "" }; Box(Modifier.height(34.dp).pulsa(true, D.rojo, Color(0xffffa8a2)) { val x = Estudio.fotos.filter { it.id in e.sel }; e.sel = emptySet(); Estudio.borra(x); hoja = "" }.padding(horizontal = 16.dp), Alignment.Center) { Texto("Eliminar", 13f, D.negro, FontWeight.SemiBold) } } } }
        "guardar" -> Hoja({ hoja = "" }) { val fs = elegidas(); var png by remember { mutableStateOf(false) }; var cal by remember { mutableStateOf(1) }; Texto(if (fs.size == 1) "Guardar 1 foto" else "Guardar ${fs.size} fotos", 17f, peso = FontWeight.Bold)
            Texto("Formato", 13f, D.suave, FontWeight.SemiBold, Modifier.padding(top = 18.dp, bottom = 8.dp)); Rejilla(listOf("JPG", "PNG"), 2) { t, mo -> Opcion(t, png == (t == "PNG"), mo) { png = t == "PNG" } }
            if (!png) { Texto("Calidad", 13f, D.suave, FontWeight.SemiBold, Modifier.padding(top = 16.dp, bottom = 8.dp)); val c = listOf("Media", "Alta", "Máxima"); Rejilla(c, 3) { t, mo -> Opcion(t, c[cal] == t, mo) { cal = c.indexOf(t) } } }
            Row(Modifier.fillMaxWidth().padding(top = 22.dp), Arrangement.spacedBy(8.dp, Alignment.End)) { BotonTexto("Cancelar") { hoja = "" }; BotonBlanco(Sistema.guardarTexto) { hoja = ""; val q = listOf(85, 95, 100)[cal]; e.porCada(fs, "Guardando", { "${if (it == 1) "1 foto guardada" else "$it fotos guardadas"} en Imágenes › Editor 2" }) { Estudio.exporta(it, png, q) } } } }
        "info" -> Hoja({ hoja = "" }) { Acerca(); val f = elegidas().singleOrNull(); if (f != null) Box(Modifier.padding(top = 16.dp)) { BotonTexto("Medir la velocidad con esta foto", base = D.boton) { Medida.empieza(f); hoja = "medida" } } else Texto("Para medir la velocidad, elige antes una foto.", 13f, D.apagado, m = Modifier.padding(top = 12.dp)) }
        "medida" -> Hoja({ hoja = "" }) { Texto("Velocidad", 17f, peso = FontWeight.Bold); Texto(Medida.texto.ifEmpty { "Midiendo… (medio minuto)" }, 13f, D.suave, lineas = 40, m = Modifier.padding(top = 12.dp)) }
    }
}

/** Lo que el PC añade a la información de la app (Actualiza.kt). En el móvil, nada. */
var masAcerca: @Composable () -> Unit = {}
@Composable fun Acerca() { Texto("Editor 2 para ${if (Sistema.escritorio) "PC" else "Android"}", 17f, peso = FontWeight.Bold); val g by produceState("…") { value = withContext(Dispatchers.IO) { runCatching { Motor.nombre() }.getOrElse { it.message ?: "?" } } }
    Texto("Versión ${Sistema.version}", 13f, C.apagado, m = Modifier.padding(top = 8.dp)); Texto("Tarjeta gráfica: $g", 13f, C.apagado, m = Modifier.padding(top = 4.dp), lineas = 2); Texto("Las fotos originales no se modifican nunca.", 13f, C.apagado, m = Modifier.padding(top = 4.dp)); Texto("Los RAW los lee rawler, una biblioteca libre (LGPL 2.1): github.com/dnglab/dnglab", 12f, C.apagado, m = Modifier.padding(top = 4.dp), lineas = 2); masAcerca() }

@Composable private fun Tirador(x: Float, min: Float, max: Float, m: Modifier, f: (Float) -> Unit) = Canvas(m.height(26.dp).pointerInput(min, max) { awaitEachGesture { val d = awaitFirstDown(); val r = 7.dp.toPx(); fun pon(p: Float) { f((min + (p - r) / (size.width - 2 * r) * (max - min)).coerceIn(min, max)) }; pon(d.position.x); while (true) { val c = awaitPointerEvent().changes.firstOrNull { it.id == d.id } ?: break; if (!c.pressed) break; pon(c.position.x); c.consume() } } }) {
    val r = 7.dp.toPx(); val y = size.height / 2; val p = r + (x - min) / (max - min) * (size.width - 2 * r); drawLine(D.pista, Offset(r, y), Offset(size.width - r, y), 2.dp.toPx(), StrokeCap.Round); drawLine(D.blanco, Offset(r, y), Offset(p, y), 2.dp.toPx(), StrokeCap.Round); drawCircle(D.panel, r + 3.dp.toPx(), Offset(p, y)); drawCircle(Color.White, r, Offset(p, y)) }

// ---------- carpetas ----------
@Composable private fun Carpetas(e: Mesa, nombra: String?, ponNombra: (String?) -> Unit, crea: () -> Unit, delPc: () -> Unit, info: () -> Unit) = Column(Modifier.width(236.dp).fillMaxHeight().background(D.panel)) {
    val s = rememberScrollState()
    Box(Modifier.weight(1f)) {
        Column(Modifier.fillMaxSize().verticalScroll(s).padding(horizontal = 8.dp, vertical = 10.dp), Arrangement.spacedBy(2.dp)) {
            Fija(e, "*", "Todas las fotos", Dibujos.todas, Estudio.fotos.size); Fija(e, "!", "Editadas", Dibujos.ajustes, Estudio.fotos.count { !it.limpia }); Fija(e, "-", "Sin carpeta", Dibujos.suelta, Estudio.fotos.count { it.carpeta == null })
            Row(Modifier.fillMaxWidth().padding(start = 10.dp, end = 4.dp, top = 12.dp), Arrangement.SpaceBetween, Alignment.CenterVertically) { Texto("Tus carpetas", 12f, D.suave, FontWeight.SemiBold); BotonDibujo(Dibujos.mas, "Nueva carpeta (Ctrl+Mayús+N)", 28.dp, 28.dp, 17.dp, f = crea) }
            Estudio.carpetas.forEach { c -> key(c) { if (nombra == c) Nombre(c) { n -> val t = n?.let { Estudio.renombra(c, it) }; if (t != null && e.carpeta == c) e.ve("c:$t"); ponNombra(null) } else Carpeta(e, c) { ponNombra(c) } } }
            if (nombra == "") Nombre("") { n -> n?.let { Estudio.nuevaCarpeta(it) }?.let { e.ve("c:$it") }; ponNombra(null) }
            Accion("Nueva carpeta", Dibujos.mas, f = crea); Sistema.Pista("Mete todas las fotos de una carpeta de Windows, con su mismo nombre") { Accion("Importar carpeta del PC", Dibujos.entra, f = delPc) }
        }
        Sistema.BarraScroll(s, Modifier.align(Alignment.CenterEnd))
    }
    Box(Modifier.padding(8.dp).fillMaxWidth().height(30.dp).pulsa(f = info).padding(horizontal = 10.dp), Alignment.CenterStart) { Texto("Editor 2 · ${Sistema.version}", 12f, D.apagado) }
}
@Composable private fun Fila(e: Mesa, v: String, destino: Boolean, m: Modifier = Modifier, c: @Composable RowScope.() -> Unit) { val on = e.ver == v; val encima = destino && e.encima == v
    DisposableEffect(v) { onDispose { e.zonas.remove(v) } }
    Row(m.fillMaxWidth().height(34.dp).then(if (destino) Modifier.onGloballyPositioned { e.zonas[v] = it.boundsInRoot() } else Modifier).then(if (encima) Modifier.border(2.dp, Color.White, RoundedCornerShape(6.dp)) else Modifier).pulsa(true, if (on) D.puesto else Color.Transparent, if (on) D.puesto else D.encima) { e.ve(v) }.padding(horizontal = 10.dp), Arrangement.spacedBy(10.dp), Alignment.CenterVertically, c) }
@Composable private fun Fija(e: Mesa, v: String, t: String, d: String, n: Int) = Fila(e, v, v == "-") { Dibujo(d); Texto(t, 13f, D.texto, if (e.ver == v) FontWeight.SemiBold else FontWeight.Normal, Modifier.weight(1f)); Texto("$n", 13f, D.apagado) }
@Composable private fun Accion(t: String, d: String, f: () -> Unit) = Row(Modifier.fillMaxWidth().height(34.dp).pulsa(f = f).padding(horizontal = 10.dp), Arrangement.spacedBy(10.dp), Alignment.CenterVertically) { Dibujo(d, color = D.suave); Texto(t, 13f, D.suave) }
@Composable private fun Carpeta(e: Mesa, c: String, renombra: () -> Unit) { val i = remember { MutableInteractionSource() }; val h by i.collectIsHoveredAsState(); val cr by rememberUpdatedState(renombra)
    Sistema.Pista("Doble clic: cambiar el nombre. Arrastra fotos aquí para guardarlas dentro.") {
        Fila(e, "c:$c", true, Modifier.hoverable(i).pointerInput(c) { awaitEachGesture { awaitFirstDown(requireUnconsumed = false); val t = currentEvent.changes.first().uptimeMillis; do { val x = awaitPointerEvent() } while (x.changes.any { it.pressed }); val d2 = withTimeoutOrNull(300) { awaitFirstDown(requireUnconsumed = false) }; if (d2 != null && d2.uptimeMillis - t < 450) cr() } }) {
            Dibujo(Dibujos.carpeta); Texto(c, 13f, D.texto, if (e.carpeta == c) FontWeight.SemiBold else FontWeight.Normal, Modifier.weight(1f))
            if (h) Box(Modifier.size(24.dp).pulsa(encima = D.pista) { if (e.carpeta == c) e.ve("*"); Estudio.quitaCarpeta(c); e.aviso = "Carpeta quitada; las fotos siguen en el Estudio" }, Alignment.Center) { Dibujo(Dibujos.equis, 14.dp, D.apagado) } else Texto("${Estudio.fotos.count { it.carpeta == c }}", 13f, D.apagado)
        } } }
/** El nombre de una carpeta mientras se escribe: Intro o un clic fuera lo aceptan, Esc lo deja como estaba. */
@Composable private fun Nombre(t: String, listo: (String?) -> Unit) { var v by remember { mutableStateOf(TextFieldValue(t, TextRange(0, t.length))) }; val f = remember { FocusRequester() }; var entrado by remember { mutableStateOf(false) }
    LaunchedEffect(Unit) { f.requestFocus() }
    Box(Modifier.fillMaxWidth().height(34.dp).padding(horizontal = 4.dp, vertical = 3.dp).clip(RoundedCornerShape(4.dp)).background(D.negro).border(1.dp, D.no, RoundedCornerShape(4.dp)).padding(horizontal = 8.dp)) {
        Campo(v, Modifier.fillMaxSize(), "Nombre de la carpeta", foco = f, tecla = { k, _ -> if (k == Key.Enter || k == Key.NumPadEnter) { Teclado.suelta(); true } else false }, alFoco = { if (it) entrado = true else if (entrado) listo(if (Teclado.cancela) null else v.text) }) { v = it } } }

// ---------- lo elegido ----------
@Composable private fun Elegidas(e: Mesa, fs: List<FotoGuardada>, edita: () -> Unit, hoja: (String) -> Unit, nueva: () -> Unit) = Row(Modifier.fillMaxWidth().height(48.dp).background(Color(0xff1f1f22)).padding(horizontal = 16.dp), Arrangement.spacedBy(6.dp), Alignment.CenterVertically) {
    Texto(if (fs.size == 1) fs[0].nombre else "${fs.size} fotos elegidas", 13f, D.texto, FontWeight.SemiBold, Modifier.widthIn(max = 190.dp).padding(end = 8.dp)); BotonBlanco("Editar", alto = 32.dp, f = edita)
    Texto("Mover a", 13f, D.apagado, m = Modifier.padding(start = 6.dp, end = 2.dp)); Desplegable("Elige carpeta", Estudio.carpetas.map { "c:$it" to it } + ("-" to "Sin carpeta") + ("+" to "Nueva carpeta…"), null, alto = 32.dp, base = D.puesto) { if (it == "+") nueva() else e.mueve(e.sel, it) }
    BotonTexto("Copiar edición", alto = 32.dp, si = fs.size == 1 && !fs[0].edicion.value.limpia) { Estudio.portapapeles = fs[0].edicion.value; e.aviso = "Edición copiada" }
    BotonTexto("Pegar edición", alto = 32.dp, si = Estudio.portapapeles != null && !e.trabajando) { val c = Estudio.portapapeles; if (c != null) e.porCada(fs, "Aplicando", { "Edición pegada en ${e.cuantas(it)}" }) { Estudio.pega(it, c) } }
    BotonTexto("Guardar", alto = 32.dp, si = !e.trabajando) { hoja("guardar") }; BotonTexto("Eliminar", color = D.rojo, alto = 32.dp) { hoja("borrar") }
    Spacer(Modifier.weight(1f)); BotonTexto("Quitar selección", color = D.suave, alto = 32.dp) { e.sel = emptySet() }
}

// ---------- fotos ----------
@Composable private fun Galeria(e: Mesa, l: List<FotoGuardada>, elige: () -> Unit, abre: (FotoGuardada) -> Unit) = Box(Modifier.fillMaxSize().pointerInput(Unit) { detectTapGestures { e.sel = emptySet() } }) {
    if (Estudio.fotos.isEmpty()) { Column(Modifier.fillMaxSize().toca(f = elige), Arrangement.Center, Alignment.CenterHorizontally) { Icono("i-open", 44.dp, C.tenue, 1.2f); Spacer(Modifier.height(14.dp)); Texto("Añade tu primera foto", 16f, D.suave, FontWeight.SemiBold); Texto(Sistema.pista, 13f, D.apagado, m = Modifier.padding(top = 6.dp)) }; return@Box }
    if (l.isEmpty()) { Texto(if (e.q.isNotBlank()) "No hay ninguna foto que se llame «${e.q.trim()}»." else if (e.ver == "!") "Todavía no has editado ninguna foto." else if (e.ver == "-") "Todas tus fotos están en alguna carpeta." else "Esta carpeta está vacía. Arrastra fotos hasta su nombre, o elígelas y usa «Mover a».", 13f, D.apagado, lineas = 4, centro = true, renglon = 20f, m = Modifier.align(Alignment.TopCenter).padding(top = 72.dp).width(340.dp)); return@Box }
    val bloques = if (Estudio.orden == "carpeta" && e.ver == "*") Estudio.carpetas.map { c -> c to l.filter { it.carpeta == c } }.filter { it.second.isNotEmpty() } + listOf("Sin carpeta" to l.filter { it.carpeta == null }).filter { it.second.isNotEmpty() } else listOf((when (e.ver) { "*" -> "Todas las fotos"; "!" -> "Editadas"; "-" -> "Sin carpeta"; else -> e.carpeta ?: "" }) to l)
    val seguidas = bloques.flatMap { it.second }; val cl by rememberUpdatedState(seguidas)
    LazyVerticalGrid(GridCells.Adaptive(Estudio.tam.dp), Modifier.fillMaxSize(), e.rejilla, PaddingValues(start = 16.dp, end = 16.dp, top = 4.dp, bottom = 24.dp), verticalArrangement = Arrangement.spacedBy(10.dp), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
        bloques.forEach { (t, fs) ->
            item("t:$t", { GridItemSpan(maxLineSpan) }) { Row(Modifier.padding(top = 12.dp), Arrangement.spacedBy(8.dp)) { Texto(t, 14f, D.texto, FontWeight.SemiBold); Texto("${fs.size}", 14f, D.apagado) } }
            items(fs, key = { it.id }) { f -> Celda(e, f, { cl }, abre) }
        }
    }
    Sistema.BarraScroll(e.rejilla, Modifier.align(Alignment.CenterEnd))
}
@Composable private fun Celda(e: Mesa, f: FotoGuardada, todas: () -> List<FotoGuardada>, abre: (FotoGuardada) -> Unit) {
    LaunchedEffect(f.id, f.id in Estudio.minis) { Estudio.leeMini(f) }; val on = f.id in e.sel; var sitio by remember { mutableStateOf(Offset.Zero) }; val i = remember { MutableInteractionSource() }; val h by i.collectIsHoveredAsState(); val cabre by rememberUpdatedState(abre)
    Column(Modifier.hoverable(i).onGloballyPositioned { sitio = it.positionInRoot() }.pointerInput(f.id) {
        var antes = 0L
        awaitEachGesture {
            val d = awaitFirstDown(); d.consume(); val k = currentEvent.keyboardModifiers; val ctrl = k.isCtrlPressed || k.isMetaPressed; val ya = f.id in e.sel; val doble = d.uptimeMillis - antes < 400 && !ctrl && !k.isShiftPressed; antes = if (ctrl || k.isShiftPressed) 0 else d.uptimeMillis
            if (doble) { antes = 0; cabre(f); return@awaitEachGesture }
            val u = e.ultima
            if (k.isShiftPressed && u != null) { val l = todas(); val a = l.indexOfFirst { it.id == u }; val b = l.indexOfFirst { it.id == f.id }; if (a >= 0 && b >= 0) e.sel = l.subList(minOf(a, b), maxOf(a, b) + 1).map { it.id }.toSet() }
            else { e.ultima = f.id; if (ctrl) e.sel = if (ya) e.sel - f.id else e.sel + f.id else if (!ya) e.sel = setOf(f.id) }
            var arrastra = false
            try {
                while (true) {
                    val c = awaitPointerEvent().changes.firstOrNull { it.id == d.id } ?: break
                    if (!c.pressed) { if (arrastra) e.encima?.let { a -> val ids = e.lleva; e.lleva = emptySet(); e.mueve(ids, a) } else if (ya && !ctrl && !k.isShiftPressed) e.sel = setOf(f.id); break }
                    if (!arrastra && (c.position - d.position).getDistance() > 7.dp.toPx()) { arrastra = true; e.punto = sitio + c.position; e.lleva = if (f.id in e.sel) e.sel else setOf(f.id) }
                    if (arrastra) { e.punto = sitio + c.position; c.consume() }
                }
            } finally { if (arrastra) e.lleva = emptySet() }
        }
    }, Arrangement.spacedBy(6.dp)) {
        Box(Modifier.fillMaxWidth().aspectRatio(1f).aro(on, 0.dp, 3.dp).clip(RoundedCornerShape(4.dp)).background(C.alto)) {
            Estudio.minis[f.id]?.let { Image(it, null, Modifier.fillMaxSize(), contentScale = ContentScale.Crop) }; if (h) Box(Modifier.fillMaxSize().background(Color.White.copy(alpha = 0.07f)))
            val ed = f.edicion.value; if (!f.limpia) Box(Modifier.align(Alignment.BottomStart).padding(6.dp).clip(RoundedCornerShape(10.dp)).background(Color.Black.copy(alpha = 0.72f)).padding(horizontal = 7.dp, vertical = 2.dp)) { Texto(ed.filtro?.let { Datos.todos[it]?.nombre } ?: "Editada", 11f, Color.White) }
            if (f.raw) MarcaRaw(Modifier.align(Alignment.TopStart).padding(6.dp))
            if (on) Box(Modifier.align(Alignment.TopEnd).padding(6.dp).size(22.dp).clip(CircleShape).background(Color.White), Alignment.Center) { Dibujo(Dibujos.visto, 14.dp, D.negro, 2.6f) }
        }
        Texto(f.nombre, 12f, if (on) Color.White else D.apagado, m = Modifier.fillMaxWidth())
    }
}
/** Lo que se arrastra, pegado al ratón. */
@Composable private fun Llevando(e: Mesa) { val l = e.lleva; if (l.isEmpty()) return
    Row(Modifier.offset { IntOffset(e.punto.x.toInt() + 14, e.punto.y.toInt() + 14) }.clip(RoundedCornerShape(8.dp)).background(D.puesto).border(1.dp, D.no, RoundedCornerShape(8.dp)).padding(6.dp), Arrangement.spacedBy(8.dp), Alignment.CenterVertically) {
        l.firstNotNullOfOrNull { Estudio.minis[it] }?.let { Image(it, null, Modifier.size(40.dp).clip(RoundedCornerShape(4.dp)), contentScale = ContentScale.Crop) }; Texto(e.cuantas(l.size), 13f, Color.White, FontWeight.SemiBold, Modifier.padding(end = 6.dp)) } }

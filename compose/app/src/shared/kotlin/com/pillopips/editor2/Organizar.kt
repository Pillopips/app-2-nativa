package com.pillopips.editor2

import androidx.compose.foundation.background
import androidx.compose.foundation.gestures.ScrollableState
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
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.boundsInRoot
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.layout.positionInRoot
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.zIndex

/**
 * Una lista que se ordena arrastrando por las tres rayas de la derecha. Va dentro de algo que se desliza (`s`, y `ventana` = lo que se ve de ello):
 * al acercarse a un borde, sigue sola. `ancho` = lo que ocupan las rayas.
 */
@Composable fun <T> Ordenable(l: List<T>, clave: (T) -> Any, s: ScrollableState, ventana: () -> Rect, alto: Dp = 48.dp, ancho: Dp = 52.dp, mueve: (List<T>) -> Unit, fila: @Composable RowScope.(T) -> Unit) {
    val cl by rememberUpdatedState(l); val cm by rememberUpdatedState(mueve); var lleva by remember { mutableStateOf(-1) }; var y by remember { mutableStateOf(0f) }; var agarre by remember { mutableStateOf(0f) }; var arriba by remember { mutableStateOf(0f) }; var h by remember { mutableStateOf(1f) }
    fun destino() = ((y - agarre + h / 2) / h).toInt().coerceIn(0, maxOf(0, cl.size - 1))
    LaunchedEffect(lleva >= 0) { while (lleva >= 0) { withFrameNanos {}; val v = ventana(); val en = arriba + y; val d = if (v.height <= 0f) 0f else if (en < v.top + h) -h / 7 else if (en > v.bottom - h) h / 7 else 0f; if (d != 0f) y += s.dispatchRawDelta(d) } }
    Column(Modifier.fillMaxWidth().onGloballyPositioned { arriba = it.positionInRoot().y }.pointerInput(Unit) { h = alto.toPx(); awaitEachGesture {
        val d = awaitFirstDown(requireUnconsumed = false); if (d.position.x < size.width - ancho.toPx() || cl.size < 2) return@awaitEachGesture
        d.consume(); val i = (d.position.y / h).toInt().coerceIn(0, cl.size - 1); y = d.position.y; agarre = d.position.y - i * h; lleva = i
        try { while (true) { val c = awaitPointerEvent().changes.firstOrNull { it.id == d.id } ?: break; if (!c.pressed) { val a = destino(); if (a != i) cm(cl.toMutableList().also { it.add(a, it.removeAt(i)) }); break }; y = c.position.y; c.consume() } } finally { lleva = -1 }
    } }) {
        val a = if (lleva >= 0) destino() else -1
        l.forEachIndexed { i, x -> key(clave(x)) { val on = i == lleva; val dy = if (on) y - agarre - i * h else if (lleva < 0) 0f else if (i in (lleva + 1)..a) -h else if (i in a until lleva) h else 0f
            Row(Modifier.fillMaxWidth().height(alto).zIndex(if (on) 1f else 0f).offset { androidx.compose.ui.unit.IntOffset(0, Math.round(dy)) }.clip(RoundedCornerShape(8.dp)).background(if (on) C.alto3 else Color.Transparent).padding(start = 6.dp), Arrangement.spacedBy(12.dp), Alignment.CenterVertically) {
                fila(x); Box(Modifier.width(ancho - 6.dp).fillMaxHeight(), Alignment.Center) { Icono("i-menu", 19.dp, if (on) C.texto else C.tenue) } } } }
    }
}

/** Los apartados de Ajustes de la ventana ancha, en el orden de fábrica. */
val APARTADOS = listOf("Luz", "Color", "Detalle", "Luna", "Grano", "Curvas", "HSL", "Tono dividido", "Acabado")

/** «Organizar»: el orden de las herramientas (en el PC, de los apartados de Ajustes), los preajustes favoritos y las fórmulas. */
@Composable fun ColumnScope.Organizar(ancha: Boolean) {
    var tab by remember { mutableStateOf("tools") }
    Texto("Organizar", 17f, peso = FontWeight.Bold); Pestanas(listOf("tools" to if (ancha) "Ajustes" else "Herramientas", "presets" to "Preajustes", "formulas" to "Fórmulas"), tab, Modifier.padding(top = 10.dp, bottom = 6.dp).offset((-11).dp)) { tab = it }
    Box(Modifier.fillMaxWidth().fillMaxHeight(if (Sistema.escritorio) 0.8f else 0.7f)) { key(tab) { var v by remember { mutableStateOf(Rect.Zero) }; val m = Modifier.fillMaxSize().onGloballyPositioned { v = it.boundsInRoot() }
        when (tab) {
            "tools" -> { val s = rememberScrollState(); Column(m.verticalScroll(s)) {
                if (ancha) Ordenable(Estudio.ordenados(APARTADOS, Estudio.ordenSecc), { it }, s, { v }, 42.dp, mueve = { Estudio.pon(Estudio.ordenSecc, it) }) { t -> Texto(t, 14f, m = Modifier.weight(1f)) }
                else Ordenable(Estudio.herramientas, { it.id }, s, { v }, mueve = { l -> Estudio.pon(Estudio.ordenHerr, l.map { it.id }) }) { h -> Icono(h.icono, 22.dp, C.suave, 1.5f); Texto(h.nombre, 14.5f, m = Modifier.weight(1f)) }
                Box(Modifier.align(Alignment.CenterHorizontally).height(46.dp).toca { Estudio.pon(if (ancha) Estudio.ordenSecc else Estudio.ordenHerr, emptyList()) }.padding(horizontal = 20.dp), Alignment.Center) { Texto("Orden de fábrica", 14f, C.apagado, FontWeight.SemiBold) } } }
            "formulas" -> if (Estudio.formulas.isEmpty()) Texto("Todavía no tienes fórmulas. En el editor, Fórmulas guarda la edición de la foto.", 13.5f, C.apagado, lineas = 3, centro = true, m = Modifier.fillMaxWidth().padding(24.dp))
                else { val s = rememberScrollState(); Column(m.verticalScroll(s)) { Ordenable(Estudio.formulas.toList(), { System.identityHashCode(it) }, s, { v }, mueve = { Estudio.ponFormulas(it) }) { q -> Texto(q.nombre, 14.5f, m = Modifier.weight(1f)); Boton("i-trash", 18.dp, color = C.apagado, caja = 40.dp) { Estudio.formulas.remove(q); Estudio.guardaPrefs() } } } }
            else -> { val s = rememberLazyListState(); LazyColumn(m, s) {
                item("favs") { val favs = Estudio.favoritos.mapNotNull { Datos.todos[it] }
                    Column { Titulo("Favoritos"); if (favs.isEmpty()) Texto("Toca la estrella de un preajuste para tenerlo aquí.", 13f, C.apagado, lineas = 2, m = Modifier.padding(horizontal = 6.dp, vertical = 8.dp))
                        else Ordenable(favs, { it.id }, s, { v }, mueve = { l -> Estudio.pon(Estudio.favoritos, l.map { it.id }) }) { p -> Muestra(p); Texto(p.nombre, 14f, m = Modifier.weight(1f)); Astro(p) } } }
                Datos.grupos.forEach { g -> item("t:${g.t}") { Titulo(g.t) }
                    items(g.l, key = { it.id }) { p -> Row(Modifier.fillMaxWidth().height(44.dp).padding(start = 6.dp, end = 46.dp), Arrangement.spacedBy(12.dp), Alignment.CenterVertically) { Muestra(p); Texto(p.nombre, 14f, m = Modifier.weight(1f)); Astro(p) } } }
            } }
        } } }
}
@Composable private fun Titulo(t: String) = Texto(t, 12f, C.apagado, FontWeight.SemiBold, Modifier.padding(start = 6.dp, top = 14.dp, bottom = 4.dp))
@Composable private fun Muestra(p: Preajuste) = Box(Modifier.size(34.dp, 24.dp).clip(RoundedCornerShape(3.dp)).background(hex(p.colores[0])))
@Composable private fun Astro(p: Preajuste) { val on = p.id in Estudio.favoritos; Box(Modifier.size(40.dp).toca { Estudio.favorito(p.id) }, Alignment.Center) { Estrella(on, 18.dp, if (on) Color.White else C.tenue) } }

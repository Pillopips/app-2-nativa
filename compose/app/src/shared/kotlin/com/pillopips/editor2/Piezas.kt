package com.pillopips.editor2

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.gestures.scrollBy
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyListState
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.composed
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.*
import androidx.compose.ui.graphics.drawscope.Fill
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.scale
import androidx.compose.ui.input.pointer.PointerEventType
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.boundsInRoot
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.launch

object C {
    val fondo = Color(0xff09090a); val alto = Color(0xff1d1d20); val alto2 = Color(0xff27272b); val alto3 = Color(0xff323237); val texto = Color(0xffededef); val suave = Color(0xffc7c7cc)
    val apagado = Color(0xff8e8e95); val tenue = Color(0xff5f5f66); val barra = Color(0xff6b6b72); val puesto = Color(0xfff2f2f3); val puestoTxt = Color(0xff0b0b0c); val pista = Color(0xff2d2d31); val rojo = Color(0xffff7b72)
}

/** Para la prueba automática: dónde ha quedado cada texto. En la app no hace nada. */
object Sonda { var on = false; val sitios = HashMap<String, Offset>() }
@Composable fun Texto(t: String, tam: Float = 13f, color: Color = C.texto, peso: FontWeight = FontWeight.Normal, m: Modifier = Modifier, lineas: Int = 1, centro: Boolean = false, renglon: Float = 0f) =
    BasicText(t, if (Sonda.on) m.onGloballyPositioned { Sonda.sitios[t] = it.boundsInRoot().center } else m, TextStyle(color = color, fontSize = tam.sp, fontWeight = peso, lineHeight = if (renglon > 0f) renglon.sp else androidx.compose.ui.unit.TextUnit.Unspecified, textAlign = if (centro) TextAlign.Center else TextAlign.Start), overflow = TextOverflow.Ellipsis, maxLines = lineas)

fun Modifier.toca(si: Boolean = true, f: () -> Unit) = composed { clickable(remember { MutableInteractionSource() }, null, si, onClick = f) }

/** Los iconos de trazo de la app de iPhone. */
@Composable fun Icono(n: String, tam: Dp = 24.dp, color: Color = C.texto, grosor: Float = 1.6f, m: Modifier = Modifier) {
    val ps = remember(n) { (Datos.iconos[n] ?: emptyList()).map { t -> val p = Path(); val o = t.o; var i = 0
        while (i < o.size) when (o[i++].toInt()) { 0 -> { p.moveTo(o[i], o[i + 1]); i += 2 } 1 -> { p.lineTo(o[i], o[i + 1]); i += 2 } 2 -> { p.cubicTo(o[i], o[i + 1], o[i + 2], o[i + 3], o[i + 4], o[i + 5]); i += 6 } else -> p.close() }
        t to p } }
    Canvas(m.size(tam)) { scale(size.width / 24f, size.width / 24f, Offset.Zero) { ps.forEach { (t, p) ->
        if (t.relleno) drawPath(p, color, t.alfa, Fill)
        if (t.linea) drawPath(p, color, t.alfa, Stroke(grosor, cap = StrokeCap.Round, join = StrokeJoin.Round, pathEffect = if (t.guiones.size >= 2) PathEffect.dashPathEffect(t.guiones) else null))
    } } }
}
@Composable fun Boton(icono: String, tam: Dp = 24.dp, si: Boolean = true, color: Color = C.texto, caja: Dp = 44.dp, f: () -> Unit) = Box(Modifier.size(caja).alpha(if (si) 1f else 0.3f).toca(si, f), Alignment.Center) { Icono(icono, tam, color) }
@Composable fun Estrella(llena: Boolean, tam: Dp, color: Color) = Canvas(Modifier.size(tam)) {
    val p = Path(); val r = size.width / 2; for (i in 0 until 10) { val a = -Math.PI / 2 + i * Math.PI / 5; val q = if (i % 2 == 0) r * 0.95f else r * 0.42f; val x = r + (q * Math.cos(a)).toFloat(); val y = r + (q * Math.sin(a)).toFloat(); if (i == 0) p.moveTo(x, y) else p.lineTo(x, y) }; p.close()
    drawPath(p, color, style = if (llena) Fill else Stroke(1.6.dp.toPx(), join = StrokeJoin.Round))
}

@Composable fun Pastilla(t: String, on: Boolean, m: Modifier = Modifier, alto: Dp = 34.dp, f: () -> Unit) = Box(m.height(alto).clip(RoundedCornerShape(17.dp)).background(if (on) C.puesto else C.alto).toca(f = f).padding(horizontal = 14.dp), Alignment.Center) { Texto(t, 13f, if (on) C.puestoTxt else C.suave, FontWeight.SemiBold) }
@Composable fun Segmentos(ops: List<String>, sel: Int, m: Modifier = Modifier, f: (Int) -> Unit) = Row(m.fillMaxWidth(), Arrangement.spacedBy(4.dp)) { ops.forEachIndexed { i, t -> Box(Modifier.weight(1f).height(42.dp).clip(RoundedCornerShape(8.dp)).background(if (i == sel) C.puesto else C.alto).toca { f(i) }, Alignment.Center) { Texto(t, 14f, if (i == sel) C.puestoTxt else C.apagado, FontWeight.SemiBold) } } }

/** Filas que se deslizan con el dedo y también con la rueda del ratón. */
fun Modifier.rueda(mueve: suspend (Float) -> Unit) = composed { val a = rememberCoroutineScope(); pointerInput(Unit) { awaitPointerEventScope { while (true) { val e = awaitPointerEvent(); if (e.type == PointerEventType.Scroll) { val d = e.changes.first().scrollDelta; a.launch { mueve((d.y + d.x) * 64f) }; e.changes.forEach { it.consume() } } } } } }
fun Modifier.rueda(s: LazyListState) = rueda { s.scrollBy(it) }
@Composable fun FilaLarga(m: Modifier = Modifier, hueco: Dp = 6.dp, c: @Composable RowScope.() -> Unit) { val s = rememberScrollState(); Row(m.rueda { s.scrollBy(it) }.horizontalScroll(s), Arrangement.spacedBy(hueco), Alignment.CenterVertically, c) }
@Composable fun Pestanas(ops: List<Pair<String, String>>, sel: String, m: Modifier = Modifier, f: (String) -> Unit) = FilaLarga(m.height(32.dp), 0.dp) { ops.forEach { (k, t) -> Box(Modifier.fillMaxHeight().toca { f(k) }.padding(horizontal = 11.dp), Alignment.Center) { Texto(t, 13f, if (k == sel) Color.White else C.apagado, if (k == sel) FontWeight.SemiBold else FontWeight.Normal) } } }

/** Deslizador como el del iPhone: se arrastra desde donde esté el dedo; dos toques lo devuelven a su sitio. */
@Composable fun Deslizador(nombre: String?, x: Float, min: Float, max: Float, origen: Float, texto: String, colores: List<Color>? = null, fija: () -> Unit, f: (Float) -> Unit) {
    val cx by rememberUpdatedState(x); val cf by rememberUpdatedState(f); val cfija by rememberUpdatedState(fija)
    Row(Modifier.fillMaxWidth().height(44.dp), verticalAlignment = Alignment.CenterVertically) {
        if (nombre != null) Texto(nombre, 13f, C.apagado, m = Modifier.width(if (nombre.length > 2) 112.dp else 24.dp))
        Canvas(Modifier.weight(1f).fillMaxHeight().pointerInput(min, max, origen) { detectTapGestures(onDoubleTap = { cf(origen); cfija() }) }
            .pointerInput(min, max) { awaitEachGesture {
                val d = awaitFirstDown(requireUnconsumed = false); val x0 = d.position.x; val y0 = d.position.y; var v0 = cx; var activo = false; val largo = size.width - 26.dp.toPx(); val boli = (cx - min) / (max - min) * largo + 13.dp.toPx(); val cerca = kotlin.math.abs(x0 - boli) < 30.dp.toPx()
                while (true) {
                    val e = awaitPointerEvent(); val c = e.changes.firstOrNull { it.id == d.id } ?: break; if (!c.pressed) { if (activo) cfija(); break }
                    val dx = c.position.x - x0; if (!activo) { if (kotlin.math.abs(c.position.y - y0) > 14.dp.toPx() && kotlin.math.abs(dx) < 8.dp.toPx()) break; if (kotlin.math.abs(dx) > 4.dp.toPx()) { activo = true; if (!cerca && c.type == androidx.compose.ui.input.pointer.PointerType.Mouse) v0 = min + (x0 - 13.dp.toPx()) / largo * (max - min) } }
                    if (activo) { var n = v0 + dx / largo * (max - min); if (kotlin.math.abs(n - origen) < (max - min) * 0.012f) n = origen; cf(n.coerceIn(min, max)); c.consume() }
                }
            } }) {
            val r = 11.dp.toPx(); val p = 13.dp.toPx(); val y = size.height / 2; val l = size.width - 2 * p; fun px(v: Float) = p + (v - min) / (max - min) * l
            if (colores != null) drawLine(Brush.horizontalGradient(colores, p, p + l), Offset(p, y), Offset(p + l, y), 4.dp.toPx(), StrokeCap.Round) else {
                drawLine(C.pista, Offset(p, y), Offset(p + l, y), 2.dp.toPx(), StrokeCap.Round); if (origen > min && origen < max) drawLine(C.tenue, Offset(px(origen), y - 5.dp.toPx()), Offset(px(origen), y + 5.dp.toPx()), 1.5.dp.toPx())
                drawLine(C.suave, Offset(px(origen), y), Offset(px(x), y), 2.dp.toPx(), StrokeCap.Round) }
            drawCircle(Color.White, r, Offset(px(x.coerceIn(min, max)), y))
        }
        Texto(texto, 13f, C.texto, FontWeight.SemiBold, Modifier.width(48.dp).padding(start = 8.dp))
    }
}
@Composable fun ColumnScope.DeAjuste(m: Modelo, id: String, nombre: String?, colores: List<Color>? = null) {
    val a = Datos.porId.getValue(id); val x = m.edicion.ve(id); val arco = colores ?: if (id.endsWith("Hue")) (0..12).map { Color.hsv(it * 30f % 360f, 0.8f, 0.95f) } else null
    Deslizador(nombre, x, a.min, a.max, a.def, valor(x, a), arco, { m.fija() }) { v -> m.cambia(m.edicion.con(id, if (a.paso >= 1f) Math.round(v).toFloat() else Math.round(v * 100) / 100f)) }
}
@Composable fun Punto(on: Boolean, tam: Dp = 26.dp, relleno: Brush, borde: Boolean = false, f: () -> Unit) = Box(Modifier.size(tam + 12.dp).toca(f = f).then(if (on) Modifier.border(2.dp, Color.White, CircleShape) else Modifier), Alignment.Center) { Box(Modifier.size(tam).clip(CircleShape).background(relleno).then(if (borde) Modifier.border(1.dp, Color.White.copy(alpha = 0.25f), CircleShape) else Modifier)) }

/** Hoja que sube desde abajo; en el PC, una ventana en el centro. */
@Composable fun Hoja(cierra: () -> Unit, c: @Composable ColumnScope.() -> Unit) = if (Sistema.escritorio) Box(Modifier.fillMaxSize().background(Color.Black.copy(alpha = 0.6f)).toca(f = cierra), Alignment.Center) {
    Column(Modifier.padding(16.dp).widthIn(max = 460.dp).fillMaxWidth().clip(RoundedCornerShape(12.dp)).background(Color(0xff1a1a1d)).border(1.dp, D.separa, RoundedCornerShape(12.dp)).toca {}.padding(horizontal = 24.dp, vertical = 22.dp), content = c)
} else Box(Modifier.fillMaxSize().background(Color.Black.copy(alpha = 0.6f)).toca(f = cierra), Alignment.BottomCenter) {
    Column(Modifier.widthIn(max = 520.dp).fillMaxWidth().clip(RoundedCornerShape(topStart = 28.dp, topEnd = 28.dp)).background(Color(0xff161618)).toca {}.navigationBarsPadding().padding(horizontal = 22.dp).padding(top = 10.dp, bottom = 24.dp)) {
        Box(Modifier.align(Alignment.CenterHorizontally).size(36.dp, 5.dp).clip(CircleShape).background(C.tenue)); Spacer(Modifier.height(18.dp)); c()
    }
}
@Composable fun FilaHoja(icono: String, t: String, detalle: String? = null, rojo: Boolean = false, f: () -> Unit) = Row(Modifier.fillMaxWidth().height(56.dp).toca(f = f), Arrangement.spacedBy(16.dp), Alignment.CenterVertically) { val c = if (rojo) C.rojo else C.texto; Icono(icono, 23.dp, c, 1.5f); Column { Texto(t, 15.5f, c, FontWeight.SemiBold); if (detalle != null) Texto(detalle, 12f, C.apagado) } }
@Composable fun BotonGrande(t: String, blanco: Boolean, m: Modifier = Modifier, si: Boolean = true, f: () -> Unit) = Box(m.height(52.dp).alpha(if (si) 1f else 0.4f).clip(RoundedCornerShape(10.dp)).background(if (blanco) C.puesto else C.alto2).toca(si, f), Alignment.Center) { Texto(t, 15f, if (blanco) C.puestoTxt else C.texto, FontWeight.SemiBold) }

package com.pillopips.editor2

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsHoveredAsState
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.composed
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.focus.onFocusChanged
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Fill
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.scale
import androidx.compose.ui.graphics.vector.PathParser
import androidx.compose.ui.input.key.Key
import androidx.compose.ui.input.key.KeyEventType
import androidx.compose.ui.input.key.isShiftPressed
import androidx.compose.ui.input.key.key
import androidx.compose.ui.input.key.onPreviewKeyEvent
import androidx.compose.ui.input.key.type
import androidx.compose.ui.input.pointer.PointerEventPass
import androidx.compose.ui.input.pointer.PointerEventType
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.boundsInRoot
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.text.TextRange
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.TextFieldValue
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.window.Popup
import androidx.compose.ui.window.PopupProperties
import kotlinx.coroutines.delay

/** Piezas del HUD de ventana ancha (PC, 1000 px o más). Medidas, colores e iconos: tools/maqueta-windows. */
const val ANCHA = 1000

object D {
    val fondo = Color(0xff0b0b0c); val panel = Color(0xff141416); val linea = Color(0xff26262a); val bloque = Color(0xff1a1a1d); val encima = Color(0xff2a2a2e); val puesto = Color(0xff2f2f34)
    val campo = Color(0xff222226); val boton = Color(0xff26262a); val texto = Color(0xffededef); val suave = Color(0xffc7c7cc); val apagado = Color(0xffa3a3ab); val no = Color(0xff77777f)
    val blanco = Color(0xfff2f2f3); val negro = Color(0xff0b0b0c); val pista = Color(0xff3f3f45); val separa = Color(0xff35353a); val rojo = Color(0xffff8a82)
}

object Dibujos {
    const val ajustes = "M4 7L12 7M16 7L20 7M16 7A2 2 0 1 1 12 7A2 2 0 1 1 16 7M4 17L7 17M11 17L20 17M11 17A2 2 0 1 1 7 17A2 2 0 1 1 11 17"
    const val efectos = "M10 4L11.6 8.4L16 10L11.6 11.6L10 16L8.4 11.6L4 10L8.4 8.4ZM18 14L18.8 16.2L21 17L18.8 17.8L18 20L17.2 17.8L15 17L17.2 16.2Z"
    const val recortar = "M7 3L7 16A2 2 0 0 0 9 18L21 18M17 21L17 8A2 2 0 0 0 15 6L3 6"
    const val bordes = "M5 3.5L19 3.5A1.5 1.5 0 0 1 20.5 5L20.5 19A1.5 1.5 0 0 1 19 20.5L5 20.5A1.5 1.5 0 0 1 3.5 19L3.5 5A1.5 1.5 0 0 1 5 3.5ZM7.5 7L16.5 7L16.5 15.5L7.5 15.5Z"
    const val capas = "M12 3.5L20.5 8.1L12 12.7L3.5 8.1ZM3.5 12.2L12 16.8L20.5 12.2M3.5 16.4L12 21L20.5 16.4"
    const val pincel = "M14.6 5.4L18.6 9.4L10.9 17.1L6.9 13.1ZM17.6 3.4C18.3 2.6 19.5 2.4 20.3 3.1C21.1 3.8 21.3 5 20.6 5.8L19.1 7.3L16.2 4.4ZM6.9 13.1C4.6 13.1 3.5 14.7 3.5 16.5C3.5 17.9 2.9 18.8 2 19.5C5.5 20.7 9.4 19.8 10.8 16.8"
    const val formulas = "M7 3L17 3A1 1 0 0 1 18 4L18 20.5L12 16.7L6 20.5L6 4A1 1 0 0 1 7 3ZM12 7.5L12 12.5M9.5 10L14.5 10"
    const val historial = "M4 12C4 15.8 6.7 19.1 10.4 19.9C14.1 20.6 17.9 18.6 19.4 15.1C20.9 11.6 19.6 7.5 16.5 5.4C13.3 3.3 9.1 3.6 6.4 6.3M4 4.5L4 8.7L8.2 8.7M12 8L12 12.4L15 14.2"
    const val vuelve = "M14.5 5L7.5 12L14.5 19"; const val abajo = "M6 9.5L12 15.5L18 9.5"; const val equis = "M6 6L18 18M18 6L6 18"; const val mas = "M12 5L12 19M5 12L19 12"; const val visto = "M5 12.5L9.6 17.1L19 7.4"
    const val deshace = "M3.5 7L3.5 12.5L9 12.5M4 12.5C4 8.7 6.7 5.4 10.4 4.6C14.1 3.9 17.9 5.9 19.4 9.4C20.9 12.9 19.6 17 16.5 19.1C13.3 21.2 9.1 20.9 6.4 18.2"
    const val rehace = "M20.5 7L20.5 12.5L15 12.5M20 12.5C20 8.7 17.3 5.4 13.6 4.6C9.9 3.9 6.1 5.9 4.6 9.4C3.1 12.9 4.4 17 7.5 19.1C10.7 21.2 14.9 20.9 17.6 18.2"
    const val ojo = "M2.5 12C2.5 12 6 5.5 12 5.5C18 5.5 21.5 12 21.5 12C21.5 12 18 18.5 12 18.5C6 18.5 2.5 12 2.5 12ZM14.8 12C14.8 13.5 13.5 14.8 12 14.8C10.5 14.8 9.2 13.5 9.2 12C9.2 10.5 10.5 9.2 12 9.2C13.5 9.2 14.8 10.5 14.8 12Z"
    const val lupa = "M17 10.5A6.5 6.5 0 1 1 4 10.5A6.5 6.5 0 0 1 17 10.5M15.5 15.5L20.5 20.5"
    const val estrella = "M12 3.8L14.5 9.1L20.3 9.8L16 13.8L17.1 19.5L12 16.7L6.9 19.5L8 13.8L3.7 9.8L9.5 9.1Z"
    const val todas = "M4 4L11 4L11 11L4 11ZM13 4L20 4L20 11L13 11ZM4 13L11 13L11 20L4 20ZM13 13L20 13L20 20L13 20Z"
    const val suelta = "M6 4L18 4A3 3 0 0 1 21 7L21 17A3 3 0 0 1 18 20L6 20A3 3 0 0 1 3 17L3 7A3 3 0 0 1 6 4ZM3.5 17.5L8.5 13L12.5 16.5L15.5 14L20.5 18"
    const val carpeta = "M3.5 7A2 2 0 0 1 5.5 5L9.5 5L11.5 7.5L18.5 7.5A2 2 0 0 1 20.5 9.5L20.5 17A2 2 0 0 1 18.5 19L5.5 19A2 2 0 0 1 3.5 17Z"
    const val entra = "M12 4L12 14.5M7.8 10.5L12 14.7L16.2 10.5M4.5 16L4.5 19.5L19.5 19.5L19.5 16"
}
@Composable fun Dibujo(d: String, tam: Dp = 18.dp, color: Color = D.texto, grosor: Float = 1.6f, m: Modifier = Modifier, lleno: Boolean = false) {
    val p = remember(d) { PathParser().parsePathString(d).toPath() }
    Canvas(m.size(tam)) { scale(size.width / 24f, size.width / 24f, Offset.Zero) { if (lleno) drawPath(p, color, style = Fill); drawPath(p, color, style = Stroke(grosor, cap = StrokeCap.Round, join = StrokeJoin.Round)) } }
}

/** Zona que se pulsa: se aclara al pasar el ratón por encima. */
fun Modifier.pulsa(si: Boolean = true, base: Color = Color.Transparent, encima: Color = D.encima, esquina: Dp = 6.dp, f: () -> Unit) = composed {
    val i = remember { MutableInteractionSource() }; val h by i.collectIsHoveredAsState()
    clip(RoundedCornerShape(esquina)).background(if (h && si) encima else base).clickable(i, null, si, onClick = f)
}
@Composable fun BotonTexto(t: String, m: Modifier = Modifier, color: Color = D.texto, base: Color = Color.Transparent, alto: Dp = 34.dp, si: Boolean = true, peso: FontWeight = FontWeight.Normal, f: () -> Unit) =
    Box(m.height(alto).alpha(if (si) 1f else 0.4f).pulsa(si, base, f = f).padding(horizontal = 12.dp), Alignment.Center) { Texto(t, 13f, color, peso) }
@Composable fun BotonBlanco(t: String, m: Modifier = Modifier, alto: Dp = 34.dp, si: Boolean = true, f: () -> Unit) =
    Box(m.height(alto).alpha(if (si) 1f else 0.4f).pulsa(si, D.blanco, Color.White, f = f).padding(horizontal = 16.dp), Alignment.Center) { Texto(t, 13f, D.negro, FontWeight.SemiBold) }
@Composable fun BotonDibujo(d: String, pista: String, ancho: Dp = 34.dp, alto: Dp = 34.dp, tam: Dp = 18.dp, si: Boolean = true, color: Color = D.texto, lleno: Boolean = false, f: () -> Unit) =
    Sistema.Pista(pista) { Box(Modifier.size(ancho, alto).alpha(if (si) 1f else 0.35f).pulsa(si, f = f), Alignment.Center) { Dibujo(d, tam, color, lleno = lleno) } }
/** Opción de una rejilla (formatos, marcos…): blanca si es la elegida. */
@Composable fun Opcion(t: String, on: Boolean, m: Modifier = Modifier, alto: Dp = 34.dp, esquina: Dp = 6.dp, f: () -> Unit) =
    Box(m.height(alto).pulsa(true, if (on) D.blanco else D.boton, if (on) Color.White else D.puesto, esquina, f).padding(horizontal = 10.dp), Alignment.Center) { Texto(t, 13f, if (on) D.negro else D.texto, if (on) FontWeight.SemiBold else FontWeight.Normal) }
@Composable fun <T> Rejilla(l: List<T>, columnas: Int, hueco: Dp = 6.dp, c: @Composable (T, Modifier) -> Unit) = Column(Modifier.fillMaxWidth(), Arrangement.spacedBy(hueco)) {
    l.chunked(columnas).forEach { f -> Row(Modifier.fillMaxWidth(), Arrangement.spacedBy(hueco)) { f.forEach { c(it, Modifier.weight(1f)) }; repeat(columnas - f.size) { Spacer(Modifier.weight(1f)) } } }
}
@OptIn(ExperimentalLayoutApi::class)
@Composable fun Fichas(l: List<String>, on: (Int) -> Boolean, m: Modifier = Modifier, f: (Int) -> Unit) = FlowRow(m, Arrangement.spacedBy(4.dp), Arrangement.spacedBy(4.dp)) { l.forEachIndexed { i, t -> Opcion(t, on(i), alto = 28.dp, esquina = 14.dp) { f(i) } } }
/** Un color para elegir; el elegido lleva un aro blanco. */
@Composable fun Color1(t: String, relleno: Brush, on: Boolean, tam: Dp = 24.dp, f: () -> Unit) = Sistema.Pista(t) {
    Box(Modifier.size(tam).drawBehind { if (on) drawCircle(Color.White, size.width / 2 + 3.dp.toPx(), style = Stroke(2.dp.toPx())) }.clip(CircleShape).background(relleno).border(1.dp, Color.White.copy(alpha = if (on) 0f else 0.2f), CircleShape).clickable(remember { MutableInteractionSource() }, null, onClick = f))
}
/** Aro blanco por fuera, con un hueco: lo elegido. */
fun Modifier.aro(on: Boolean, hueco: Dp = 2.dp, grosor: Dp = 2.dp, esquina: Dp = 4.dp) = if (!on) this else drawBehind { val g = grosor.toPx(); val o = hueco.toPx() + g / 2; val r = esquina.toPx() + o; drawRoundRect(Color.White, Offset(-o, -o), Size(size.width + 2 * o, size.height + 2 * o), CornerRadius(r, r), Stroke(g)) }

// ---------- escribir ----------
/** El campo en el que se escribe. Mientras hay uno, los atajos de una tecla no actúan; un clic fuera o Esc lo sueltan. */
object Teclado { var campo by mutableStateOf<Any?>(null); var zona = Rect.Zero; var cancela = false; var suelta: () -> Unit = {}; val escribiendo get() = campo != null }
/** Va en la raíz: un clic fuera del campo lo suelta. */
fun Modifier.sueltaCampo() = composed { val fm = LocalFocusManager.current; LaunchedEffect(fm) { Teclado.suelta = { fm.clearFocus() } }
    pointerInput(Unit) { awaitPointerEventScope { while (true) { val e = awaitPointerEvent(PointerEventPass.Initial); if (e.type == PointerEventType.Press && Teclado.escribiendo && !Teclado.zona.contains(e.changes.first().position)) fm.clearFocus() } } } }

@Composable fun Campo(v: TextFieldValue, m: Modifier = Modifier, pista: String = "", derecha: Boolean = false, foco: FocusRequester? = null, tecla: (Key, Boolean) -> Boolean = { _, _ -> false }, alFoco: (Boolean) -> Unit = {}, cambia: (TextFieldValue) -> Unit) {
    val yo = remember { Any() }; var zona by remember { mutableStateOf(Rect.Zero) }; var dentro by remember { mutableStateOf(false) }; val est = TextStyle(D.texto, 13.sp, textAlign = if (derecha) TextAlign.End else TextAlign.Start)
    DisposableEffect(Unit) { onDispose { if (Teclado.campo === yo) Teclado.campo = null } }
    BasicTextField(v, cambia, m.onGloballyPositioned { zona = it.boundsInRoot(); if (Teclado.campo === yo) Teclado.zona = zona }.then(if (foco != null) Modifier.focusRequester(foco) else Modifier)
        .onFocusChanged { if (it.isFocused != dentro) { dentro = it.isFocused; if (dentro) { Teclado.campo = yo; Teclado.zona = zona; Teclado.cancela = false } else if (Teclado.campo === yo) Teclado.campo = null; alFoco(dentro) } }
        .onPreviewKeyEvent { it.type == KeyEventType.KeyDown && tecla(it.key, it.isShiftPressed) }, textStyle = est, singleLine = true, cursorBrush = SolidColor(Color.White),
        decorationBox = { c -> Box(Modifier.fillMaxSize(), if (derecha) Alignment.CenterEnd else Alignment.CenterStart) { if (v.text.isEmpty() && pista.isNotEmpty()) Texto(pista, 13f, D.apagado); c() } })
}
@Composable fun Buscador(t: String, pista: String, m: Modifier = Modifier, foco: FocusRequester? = null, f: (String) -> Unit) {
    var v by remember { mutableStateOf(TextFieldValue(t)) }; if (v.text != t) v = TextFieldValue(t, TextRange(t.length))
    Row(m.height(34.dp).clip(RoundedCornerShape(6.dp)).background(D.campo).padding(horizontal = 10.dp), Arrangement.spacedBy(8.dp), Alignment.CenterVertically) {
        Dibujo(Dibujos.lupa, 16.dp, D.apagado); Campo(v, Modifier.weight(1f).fillMaxHeight(), pista, foco = foco) { v = it; f(it.text) }
        if (t.isNotEmpty()) Box(Modifier.size(22.dp).pulsa { f("") }, Alignment.Center) { Dibujo(Dibujos.equis, 13.dp, D.apagado) }
    }
}

// ---------- controles ----------
private fun numero(s: String) = s.trim().replace(',', '.').replace('−', '-').removePrefix("+").removeSuffix("°").toFloatOrNull()
/** El número de un control: se puede escribir, y con las flechas sube y baja. `y` es el valor tal como se lee. */
@Composable private fun Numero(texto: String, y: Float, paso: Float, fija: () -> Unit, pon: (Float) -> Unit) {
    var escrito by remember { mutableStateOf<TextFieldValue?>(null) }; val cy by rememberUpdatedState(y); val ct by rememberUpdatedState(texto); val cpon by rememberUpdatedState(pon); val cfija by rememberUpdatedState(fija); var antes by remember { mutableStateOf(0f) }
    LaunchedEffect(escrito != null) { if (escrito != null) { delay(70); escrito = escrito?.let { it.copy(selection = TextRange(0, it.text.length)) } } }
    Campo(escrito ?: TextFieldValue(texto), Modifier.size(46.dp, 24.dp).clip(RoundedCornerShape(4.dp)).background(D.boton).padding(horizontal = 6.dp), derecha = true,
        tecla = { k, mayus -> when (k) {
            Key.Enter, Key.NumPadEnter -> { Teclado.suelta(); true }
            Key.DirectionUp, Key.DirectionDown -> { val n = (escrito?.let { numero(it.text) } ?: cy) + paso * (if (mayus) 10 else 1) * (if (k == Key.DirectionUp) 1 else -1); cpon(n); escrito = null; true }
            else -> false } },
        alFoco = { if (it) { antes = cy; escrito = TextFieldValue(ct) } else { escrito = null; if (Teclado.cancela) cpon(antes); cfija() } }) { v -> val otro = v.text != (escrito?.text ?: ct); escrito = v; if (otro) numero(v.text)?.let { cpon(it) } }
}
/** Un control con su nombre, su barra y su número. La rueda del ratón no lo toca: solo mueve el panel. Doble clic: vuelve a su sitio. */
@Composable fun Barra(nombre: String, x: Float, min: Float, max: Float, origen: Float, texto: String, y: Float, paso: Float = 0.1f, colores: List<Color>? = null, tocado: Boolean = kotlin.math.abs(x - origen) > 1e-4f, escribe: (Float) -> Unit, fija: () -> Unit, f: (Float) -> Unit) {
    val cf by rememberUpdatedState(f); val cfija by rememberUpdatedState(fija)
    Row(Modifier.fillMaxWidth().height(30.dp), Arrangement.spacedBy(8.dp), Alignment.CenterVertically) {
        Texto(nombre, 13f, if (tocado) Color.White else D.suave, m = Modifier.width(104.dp).pointerInput(origen) { detectTapGestures(onDoubleTap = { cf(origen); cfija() }) })
        Canvas(Modifier.weight(1f).height(26.dp).pointerInput(min, max, origen) { detectTapGestures(onDoubleTap = { cf(origen); cfija() }) }.pointerInput(min, max, origen) { awaitEachGesture {
            val d = awaitFirstDown(requireUnconsumed = false); val r = 7.dp.toPx(); val largo = size.width - 2 * r
            fun pon(px: Float) { var n = min + (px - r) / largo * (max - min); if (origen > min && kotlin.math.abs(n - origen) < (max - min) * 0.012f) n = origen; cf(n.coerceIn(min, max)) }
            pon(d.position.x)
            while (true) { val c = awaitPointerEvent().changes.firstOrNull { it.id == d.id } ?: break; if (!c.pressed) { cfija(); break }; if (c.position != c.previousPosition) { pon(c.position.x); c.consume() } }
        } }) {
            val r = 7.dp.toPx(); val l = size.width - 2 * r; val yy = size.height / 2; val g = 2.dp.toPx(); fun px(v: Float) = r + (v.coerceIn(min, max) - min) / (max - min) * l
            if (colores != null) drawLine(Brush.horizontalGradient(colores, r, r + l), Offset(r, yy), Offset(r + l, yy), 4.dp.toPx(), StrokeCap.Round)
            else { drawLine(D.pista, Offset(0f, yy), Offset(size.width, yy), g); val a = px(if (origen > min && origen < max) origen else min); val b = px(x); if (a != b) drawLine(D.blanco, Offset(a, yy), Offset(b, yy), g) }
            drawCircle(D.panel, r + 3.dp.toPx(), Offset(px(x), yy)); drawCircle(Color.White, r, Offset(px(x), yy))
        }
        Numero(texto, y, paso, fija, escribe)
    }
}
@Composable fun BarraAjuste(m: Modelo, id: String, nombre: String, colores: List<Color>? = null) {
    val a = Datos.porId.getValue(id); val x = m.edicion.ve(id); val arco = colores ?: if (id.endsWith("Hue")) (0..12).map { Color.hsv(it * 30f % 360f, 0.8f, 0.95f) } else null
    Barra(nombre, x, a.min, a.max, a.def, valor(x, a), enPantalla(x, a), if (a.paso >= 1f) 1f else 0.1f, arco, id in m.edicion.v, { m.cambia(m.edicion.con(id, Math.round(delPantalla(it, a) * 1000) / 1000f)) }, { m.fija() }) { v -> m.cambia(m.edicion.con(id, if (a.paso >= 1f) Math.round(v).toFloat() else Math.round(v * 100) / 100f)) }
}
/** Control que se lee tal cual (porcentajes, grados, la intensidad del preajuste…). `k` = lo que se lee por cada unidad. */
@Composable fun BarraLibre(m: Modelo, nombre: String, x: Float, min: Float, max: Float, origen: Float, k: Float = 1f, decimales: Boolean = true, signo: Boolean = false, fin: String = "", pon: (Edicion, Float) -> Edicion) {
    val y = x * k; val t = (if (decimales) "%.1f".format(java.util.Locale.ROOT, kotlin.math.abs(y)).replace('.', ',') else "${Math.round(kotlin.math.abs(y))}").let { if (kotlin.math.abs(y) < 0.05f) "0" else if (y < 0) "−$it" else if (signo) "+$it" else it } + fin
    fun red(v: Float) = if (decimales) Math.round(v * k * 10) / 10f / k else Math.round(v * k) / k
    Barra(nombre, x, min, max, origen, t, y, if (decimales) 0.1f else 1f, null, kotlin.math.abs(x - origen) > 1e-3f, { m.cambia(pon(m.edicion, (it / k).coerceIn(min, max))) }, { m.fija() }) { m.cambia(pon(m.edicion, red(it))) }
}

/** Apartado plegable del panel de la izquierda. Se acuerda de si estaba abierto. */
@Composable fun Seccion(t: String, tocada: Boolean, clave: String = t, c: @Composable ColumnScope.() -> Unit) {
    val on = clave in Estudio.abiertas
    Column(Modifier.fillMaxWidth()) {
        Row(Modifier.fillMaxWidth().height(40.dp).pulsa(esquina = 0.dp) { Estudio.abre(clave) }.padding(start = 16.dp, end = 14.dp), Arrangement.spacedBy(8.dp), Alignment.CenterVertically) {
            Texto(t, 13f, D.texto, FontWeight.SemiBold, Modifier.weight(1f)); if (tocada) Box(Modifier.size(6.dp).clip(CircleShape).background(Color.White)); Dibujo(Dibujos.abajo, 16.dp, D.apagado, m = Modifier.rotate(if (on) 180f else 0f))
        }
        if (on) Column(Modifier.fillMaxWidth().padding(start = 16.dp, end = 16.dp, bottom = 12.dp), content = c)
        Box(Modifier.fillMaxWidth().height(1.dp).background(D.linea))
    }
}
@Composable fun Rotulo(t: String, arriba: Dp = 0.dp) = Texto(t, 13f, D.texto, FontWeight.SemiBold, Modifier.padding(top = arriba, bottom = 10.dp))

/** Lista desplegable. */
@Composable fun Desplegable(texto: String, ops: List<Pair<String, String>>, sel: String?, m: Modifier = Modifier, alto: Dp = 34.dp, base: Color = D.campo, f: (String) -> Unit) {
    var on by remember { mutableStateOf(false) }; val y = with(LocalDensity.current) { (alto + 4.dp).roundToPx() }
    Box(m) {
        Row(Modifier.height(alto).pulsa(true, base) { on = !on }.padding(start = 10.dp, end = 8.dp), Arrangement.spacedBy(6.dp), Alignment.CenterVertically) { Texto(texto, 13f); Dibujo(Dibujos.abajo, 14.dp, D.apagado) }
        if (on) { Sistema.Atras(true) { on = false }
            Popup(Alignment.TopStart, IntOffset(0, y), { on = false }, PopupProperties(focusable = true)) {
                Column(Modifier.widthIn(min = 190.dp, max = 320.dp).heightIn(max = 420.dp).clip(RoundedCornerShape(8.dp)).background(D.campo).border(1.dp, D.pista, RoundedCornerShape(8.dp)).verticalScroll(rememberScrollState()).padding(4.dp).width(IntrinsicSize.Max)) {
                    ops.forEach { (k, t) -> Row(Modifier.fillMaxWidth().height(32.dp).pulsa(encima = D.puesto) { on = false; f(k) }.padding(horizontal = 10.dp), Arrangement.spacedBy(12.dp), Alignment.CenterVertically) { Texto(t, 13f, if (k == sel) Color.White else D.suave, if (k == sel) FontWeight.SemiBold else FontWeight.Normal, Modifier.weight(1f)); if (k == sel) Dibujo(Dibujos.visto, 14.dp, Color.White, 2.2f) } }
                } } }
    }
}

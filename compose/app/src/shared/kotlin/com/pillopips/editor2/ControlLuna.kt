package com.pillopips.editor2

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.unit.dp
import kotlinx.coroutines.delay

/** Dónde está la luna que se está ajustando: centro (fracción de la foto) y radio (fracción del lado largo). `zona`: hasta dónde llega «Tamaño», en radios (0 = es solo para enseñar la luna). Cada una enseña su círculo una vez. */
class MarcaLuna(val x: Float, val y: Float, val r: Float, val zona: Float = 0f)
/** `AHI_NO`: donde se ha tocado no hay ninguna, y sigue la de antes. `NI_AHI`: ni ahí ni antes. */
enum class VeLuna { BUSCA, SI, NO, AHI_NO, NI_AHI }

/** Por dónde empieza el control al poner un filtro de VSCO. */
const val LUNA = 8f

/**
 * El control «Luna»: de 0 a 12, la apaga y le marca las manchas; con «Resplandor» conserva o gana luz alrededor y con «Tamaño» se elige hasta dónde llega. La app la busca sola; si no la ve o coge otra cosa, se toca en la foto (`Lienzo`).
 * Mientras está a la vista, la foto se ve sin marco. `empieza`: si estaba a 0 sin haberlo tocado, al abrirlo sube ya a 8 (en el móvil, ✕ lo deja como estaba).
 */
@Composable fun ControlLuna(m: Modelo, empieza: Boolean, barra: @Composable (alMoverTam: () -> Unit) -> Unit) {
    var moviendo by remember(m) { mutableStateOf(false) }
    DisposableEffect(m) { m.abreLuna(); onDispose { m.cierraLuna() } }
    LaunchedEffect(m, m.edicion.lunaEn, m.otraLuna) { m.buscaLuna(empieza) }
    if (m.conTomas) { Texto("Con una doble exposición la luna no se ajusta.", 12.5f, D.apagado, lineas = 2, centro = !Sistema.escritorio, m = Modifier.fillMaxWidth().padding(vertical = 10.dp)); return }
    val si = m.veLuna != VeLuna.NO && m.veLuna != VeLuna.NI_AHI
    Box { Box(Modifier.alpha(if (si) 1f else 0.35f)) { barra { moviendo = true } }; if (!si) Box(Modifier.matchParentSize().pointerInput(Unit) {}) }
    LaunchedEffect(m, m.edicion.lunaTam) { if (moviendo) m.veZona() }
    val pc = Sistema.escritorio
    Texto(when (m.veLuna) {
        VeLuna.BUSCA -> "Buscando la luna…"
        VeLuna.SI -> if (pc) "¿Ha cogido otra cosa? Haz clic en la luna." else "¿Ha cogido otra cosa? Toca la luna en la foto."
        VeLuna.NO -> if (pc) "No veo la luna. Haz clic en ella." else "No veo la luna. Tócala en la foto."
        else -> if (pc) "Ahí no veo una luna. Amplía la foto y haz clic justo encima." else "Ahí no veo una luna. Amplía la foto y toca justo encima."
    }, 12.5f, D.apagado, lineas = 2, renglon = 17f, centro = !pc, m = Modifier.fillMaxWidth().heightIn(min = 34.dp).padding(top = 4.dp))
}

/** El círculo que enseña un momento qué luna ha cogido. Va dentro de la foto; `z` = cuánto está ampliada. */
@Composable fun AroLuna(m: Modelo, l: MarcaLuna, z: Float) {
    val a = remember(l) { Animatable(1f) }; LaunchedEffect(l) { delay(1500); a.animateTo(0f, tween(300)) }
    Canvas(Modifier.fillMaxSize()) {
        val fw = m.ancho.toFloat(); val fh = m.alto.toFloat(); if (a.value <= 0f || fw < 1f) return@Canvas
        val g = m.edicion.geo; val c = g.corte(fw, fh); val k = minOf(size.width / c.w, size.height / c.h); val (x, y) = g.aVista(fw, fh, l.x, l.y)
        val en = Offset(size.width / 2 + (x - 0.5f) * c.w * k, size.height / 2 + (y - 0.5f) * c.h * k); val r = if (l.zona > 0f) l.r * l.zona * maxOf(fw, fh) * k else maxOf(12.dp.toPx() / z, l.r * maxOf(fw, fh) * k + 5.dp.toPx() / z)
        drawCircle(Color.Black.copy(alpha = 0.35f * a.value), r, en, style = Stroke(4.dp.toPx() / z)); drawCircle(Color.White.copy(alpha = a.value), r, en, style = Stroke(1.5.dp.toPx() / z))
    }
}

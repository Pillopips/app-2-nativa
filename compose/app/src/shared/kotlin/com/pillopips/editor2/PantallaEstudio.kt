package com.pillopips.editor2

import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.combinedClickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

/** Raíz: el Estudio (galería) o el editor. */
@Composable fun App(abrirYa: List<Entrada> = emptyList(), listo: () -> Unit = {}) {
    var modelo by remember { mutableStateOf<Modelo?>(null) }; val ambito = rememberCoroutineScope()
    fun entra(l: List<Entrada>) { ambito.launch { val n = withContext(Dispatchers.IO) { l.map { Estudio.importa(it) } }; n.reversed().forEach { Estudio.anade(it) }; if (n.size == 1 && modelo == null) modelo = Modelo(n[0]) } }
    LaunchedEffect(abrirYa) { if (abrirYa.isNotEmpty()) { entra(abrirYa); listo() } }
    Box(Modifier.fillMaxSize().background(C.fondo)) { val m = modelo; if (m == null) PantallaEstudio({ entra(it) }) { modelo = Modelo(it) } else PantallaEditor(m) { modelo = null } }
}

@OptIn(ExperimentalFoundationApi::class)
@Composable fun PantallaEstudio(importa: (List<Entrada>) -> Unit, abre: (FotoGuardada) -> Unit) {
    var sel by remember { mutableStateOf(setOf<String>()) }; var info by remember { mutableStateOf(false) }; val elige = Sistema.selector(importa)
    Sistema.Atras(sel.isNotEmpty()) { sel = emptySet() }
    Box(Modifier.fillMaxSize().safeDrawingPadding()) {
        Column {
            Row(Modifier.fillMaxWidth().height(56.dp).padding(horizontal = 8.dp), Arrangement.SpaceBetween, Alignment.CenterVertically) {
                if (sel.isEmpty()) Boton("i-menu") { info = true } else Boton("i-x") { sel = emptySet() }
                Texto(if (sel.isEmpty()) "Estudio" else if (sel.size == 1) "1 seleccionada" else "${sel.size} seleccionadas", 17f, peso = FontWeight.Bold)
                if (sel.isEmpty()) Spacer(Modifier.size(44.dp)) else Boton("i-trash", color = C.rojo) { Estudio.fotos.filter { it.id in sel }.forEach { Estudio.borra(it) }; sel = emptySet() }
            }
            if (Estudio.fotos.isEmpty()) Column(Modifier.fillMaxSize().toca(f = elige), Arrangement.Center, Alignment.CenterHorizontally) { Icono("i-open", 44.dp, C.tenue, 1.2f); Spacer(Modifier.height(14.dp)); Texto("Añade tu primera foto", 16f, C.suave, FontWeight.SemiBold); Texto(Sistema.pista, 13f, C.apagado, m = Modifier.padding(top = 6.dp)) }
            else LazyVerticalGrid(if (Sistema.escritorio) GridCells.Adaptive(170.dp) else GridCells.Fixed(3), Modifier.fillMaxSize(), contentPadding = PaddingValues(bottom = 96.dp), verticalArrangement = Arrangement.spacedBy(2.dp), horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                items(Estudio.fotos, key = { it.id }) { f ->
                    LaunchedEffect(f.id) { withContext(Dispatchers.IO) { Estudio.leeMini(f.id) } }; val on = f.id in sel; fun marca() { sel = if (on) sel - f.id else sel + f.id }
                    Box(Modifier.aspectRatio(0.75f).background(C.alto).combinedClickable(remember { MutableInteractionSource() }, null, onLongClick = { marca() }) { if (sel.isEmpty()) abre(f) else marca() }) {
                        Estudio.minis[f.id]?.let { Image(it, null, Modifier.fillMaxSize(), contentScale = ContentScale.Crop) }
                        if (!f.edicion.value.limpia) Icono("i-adjust", 16.dp, Color.White, 2f, Modifier.align(Alignment.BottomStart).padding(8.dp))
                        if (on) Box(Modifier.fillMaxSize().background(Color.Black.copy(alpha = 0.45f)).border(3.dp, Color.White)) { Box(Modifier.align(Alignment.TopEnd).padding(8.dp).size(24.dp).clip(CircleShape).background(Color.White), Alignment.Center) { Icono("i-check", 16.dp, Color.Black, 2.4f) } }
                    }
                }
            }
        }
        Box(Modifier.align(Alignment.BottomEnd).padding(24.dp).size(60.dp).clip(CircleShape).background(C.alto3).toca(f = elige), Alignment.Center) { Icono("i-plus", 28.dp) }
    }
    if (info) Hoja({ info = false }) { Texto("Editor 2 para ${if (Sistema.escritorio) "PC" else "Android"}", 17f, peso = FontWeight.Bold); val g by produceState("…") { value = withContext(Dispatchers.IO) { runCatching { Motor.nombre() }.getOrElse { it.message ?: "?" } } }
        Texto("Versión ${Sistema.version}", 13f, C.apagado, m = Modifier.padding(top = 8.dp)); Texto("Tarjeta gráfica: $g", 13f, C.apagado, m = Modifier.padding(top = 4.dp), lineas = 2); Texto("Las fotos originales no se modifican nunca.", 13f, C.apagado, m = Modifier.padding(top = 4.dp)) }
}

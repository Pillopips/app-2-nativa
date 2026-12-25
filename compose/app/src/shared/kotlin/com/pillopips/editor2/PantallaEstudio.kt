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
import androidx.compose.foundation.shape.RoundedCornerShape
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
    var modelo by remember { mutableStateOf<Modelo?>(null) }; val ambito = rememberCoroutineScope(); val mesa = remember { Mesa(ambito) }
    fun entra(l: List<Entrada>) { if (l.isNotEmpty()) ambito.launch {
        val n = mutableListOf<FotoGuardada>(); val aqui = mesa.carpeta
        l.forEachIndexed { i, e -> if (l.size > 1) mesa.aviso = "Añadiendo ${i + 1} de ${l.size}…"
            withContext(Dispatchers.IO) { runCatching { Estudio.importa(e) }.getOrNull() }?.let { f -> f.carpeta = e.carpeta?.let { Estudio.nuevaCarpeta(it) } ?: aqui; Estudio.anade(f, n.size); n.add(f); if (n.size % 25 == 0) Estudio.guarda() } }
        Estudio.guarda(); l.first().carpeta?.let { c -> Estudio.carpetas.firstOrNull { it.equals(c.trim(), true) }?.let { mesa.ve("c:$it") } }
        if (n.size < l.size) mesa.aviso = "${l.size - n.size} no se han podido añadir" else if (l.size > 1) mesa.aviso = "${n.size} fotos añadidas"
        // con una foto abierta no se deja a medias: las nuevas esperan en el Estudio
        modelo?.let { it.aviso = if (n.isEmpty()) "No se ha podido añadir" else if (n.size == 1) "Foto añadida al Estudio" else "${n.size} fotos añadidas al Estudio" }
        if (l.size == 1 && n.size == 1 && l[0].carpeta == null && modelo == null) modelo = Modelo(n[0])
    } }
    LaunchedEffect(abrirYa) { if (abrirYa.isNotEmpty()) { entra(abrirYa); listo() } }
    // al cerrar la ventana con una foto abierta, se queda guardada como borrador
    SideEffect { Sistema.alCerrar = { modelo?.let { it.cierra(true); it.espera() } } }
    BoxWithConstraints(Modifier.fillMaxSize().background(C.fondo).sueltaCampo()) {
        val ancha = Sistema.escritorio && maxWidth >= ANCHA.dp; val m = modelo
        if (m != null) PantallaEditor(m, ancha) { modelo = null } else if (ancha) EstudioAncho(mesa, { entra(it) }) { modelo = Modelo(it) } else PantallaEstudio({ entra(it) }) { modelo = Modelo(it) }
    }
}

@OptIn(ExperimentalFoundationApi::class)
@Composable fun PantallaEstudio(importa: (List<Entrada>) -> Unit, abre: (FotoGuardada) -> Unit) {
    var sel by remember { mutableStateOf(setOf<String>()) }; var info by remember { mutableStateOf(false) }; val elige = Sistema.selector(importa); val archivos = Sistema.selectorArchivos(importa)
    Sistema.Atras(sel.isNotEmpty()) { sel = emptySet() }
    Box(Modifier.fillMaxSize().safeDrawingPadding()) {
        Column {
            Row(Modifier.fillMaxWidth().height(56.dp).padding(horizontal = 8.dp), Arrangement.SpaceBetween, Alignment.CenterVertically) {
                if (sel.isEmpty()) Boton("i-menu") { info = true } else Boton("i-x") { sel = emptySet() }
                Texto(if (sel.isEmpty()) "Estudio" else if (sel.size == 1) "1 seleccionada" else "${sel.size} seleccionadas", 17f, peso = FontWeight.Bold)
                if (sel.isEmpty()) Spacer(Modifier.size(44.dp)) else Boton("i-trash", color = C.rojo) { Estudio.borra(Estudio.fotos.filter { it.id in sel }); sel = emptySet() }
            }
            if (Estudio.fotos.isEmpty()) Column(Modifier.fillMaxSize().toca(f = elige), Arrangement.Center, Alignment.CenterHorizontally) { Icono("i-open", 44.dp, C.tenue, 1.2f); Spacer(Modifier.height(14.dp)); Texto("Añade tu primera foto", 16f, C.suave, FontWeight.SemiBold); Texto(Sistema.pista, 13f, C.apagado, m = Modifier.padding(top = 6.dp)) }
            else LazyVerticalGrid(if (Sistema.escritorio) GridCells.Adaptive(170.dp) else GridCells.Fixed(3), Modifier.fillMaxSize(), contentPadding = PaddingValues(bottom = 96.dp), verticalArrangement = Arrangement.spacedBy(2.dp), horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                items(Estudio.fotos, key = { it.id }) { f ->
                    LaunchedEffect(f.id, f.id in Estudio.minis) { Estudio.leeMini(f) }; val on = f.id in sel; fun marca() { sel = if (on) sel - f.id else sel + f.id }
                    Box(Modifier.aspectRatio(0.75f).background(C.alto).combinedClickable(remember { MutableInteractionSource() }, null, onLongClick = { marca() }) { if (sel.isEmpty()) abre(f) else marca() }) {
                        Estudio.minis[f.id]?.let { Image(it, null, Modifier.fillMaxSize(), contentScale = ContentScale.Crop) }
                        if (!f.limpia) Icono("i-adjust", 16.dp, Color.White, 2f, Modifier.align(Alignment.BottomStart).padding(8.dp))
                        if (f.raw) MarcaRaw(Modifier.align(Alignment.TopStart).padding(7.dp))
                        if (on) Box(Modifier.fillMaxSize().background(Color.Black.copy(alpha = 0.45f)).border(3.dp, Color.White)) { Box(Modifier.align(Alignment.TopEnd).padding(8.dp).size(24.dp).clip(CircleShape).background(Color.White), Alignment.Center) { Icono("i-check", 16.dp, Color.Black, 2.4f) } }
                    }
                }
            }
        }
        if (!Sistema.escritorio) Box(Modifier.align(Alignment.BottomEnd).padding(end = 96.dp, bottom = 30.dp).height(48.dp).clip(CircleShape).background(C.alto3).toca(f = archivos).padding(horizontal = 18.dp), Alignment.Center) { Texto("Archivos y RAW", 14f, peso = FontWeight.SemiBold) }
        Box(Modifier.align(Alignment.BottomEnd).padding(24.dp).size(60.dp).clip(CircleShape).background(C.alto3).toca(f = elige), Alignment.Center) { Icono("i-plus", 28.dp) }
    }
    if (info) Hoja({ info = false }) { Acerca() }
}

/** La marca de los RAW en la galería. */
@Composable fun MarcaRaw(m: Modifier) = Box(m.clip(RoundedCornerShape(4.dp)).background(Color.Black.copy(alpha = 0.55f)).padding(horizontal = 5.dp, vertical = 2.dp)) { Texto("RAW", 10f, Color.White, FontWeight.Bold) }

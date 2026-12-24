package com.pillopips.editor2

import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.draganddrop.dragAndDropTarget
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.ExperimentalComposeUiApi
import androidx.compose.ui.Modifier
import androidx.compose.ui.draganddrop.DragAndDropEvent
import androidx.compose.ui.draganddrop.DragAndDropTarget
import androidx.compose.ui.draganddrop.awtTransferable
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import kotlinx.coroutines.delay
import java.awt.datatransfer.DataFlavor
import java.io.File

/** Fotos y carpetas que se sueltan en cualquier sitio de la ventana, también con una foto abierta (entonces se añaden al Estudio). */
@OptIn(ExperimentalFoundationApi::class, ExperimentalComposeUiApi::class)
@Composable fun Arrastre(llegan: (List<Entrada>) -> Unit, c: @Composable () -> Unit) {
    var encima by remember { mutableStateOf(false) }; var aviso by remember { mutableStateOf("") }; val cllegan by rememberUpdatedState(llegan)
    LaunchedEffect(aviso) { if (aviso.isNotEmpty()) { delay(5000); aviso = "" } }
    val sitio = remember { object : DragAndDropTarget {
        override fun onEntered(event: DragAndDropEvent) { encima = true }
        override fun onExited(event: DragAndDropEvent) { encima = false }
        override fun onEnded(event: DragAndDropEvent) { encima = false }
        override fun onDrop(event: DragAndDropEvent): Boolean {
            encima = false; val fs = runCatching { (event.awtTransferable.getTransferData(DataFlavor.javaFileListFlavor) as List<*>).filterIsInstance<File>() }.getOrDefault(emptyList()); if (fs.isEmpty()) return false
            val l = Sistema.lee(fs); val no = fs.count { it.isFile } - l.count { it.carpeta == null }
            aviso = if (l.isEmpty()) "Ahí no hay fotos que Editor 2 pueda abrir en el PC. De momento: JPG, PNG, WebP y TIFF." else if (no == 1) "Un archivo se ha quedado fuera: en el PC, de momento, JPG, PNG, WebP y TIFF." else if (no > 1) "$no archivos se han quedado fuera: en el PC, de momento, JPG, PNG, WebP y TIFF." else ""
            println("ARRASTRE ${fs.size} archivos, ${l.size} fotos"); if (l.isNotEmpty()) cllegan(l); return true
        }
    } }
    Box(Modifier.fillMaxSize().dragAndDropTarget({ e -> runCatching { e.awtTransferable.isDataFlavorSupported(DataFlavor.javaFileListFlavor) }.getOrDefault(false) }, sitio)) {
        c()
        if (encima) Box(Modifier.fillMaxSize().background(Color.Black.copy(alpha = 0.6f)).padding(24.dp).border(2.dp, Color.White, RoundedCornerShape(12.dp)), Alignment.Center) { Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(12.dp)) { Dibujo(Dibujos.entra, 44.dp, Color.White); Texto("Suelta aquí tus fotos", 18f, Color.White, FontWeight.SemiBold) } }
        if (aviso.isNotEmpty()) Box(Modifier.align(Alignment.BottomCenter).padding(bottom = 48.dp).clip(CircleShape).background(D.puesto).padding(horizontal = 18.dp, vertical = 10.dp)) { Texto(aviso, 13f, D.texto, lineas = 2) }
    }
}

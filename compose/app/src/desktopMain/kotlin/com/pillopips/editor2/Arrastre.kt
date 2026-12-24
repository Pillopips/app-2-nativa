package com.pillopips.editor2

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import kotlinx.coroutines.delay
import java.awt.Component
import java.awt.Container
import java.awt.Window
import java.awt.datatransfer.DataFlavor
import java.awt.dnd.DnDConstants
import java.awt.dnd.DropTarget
import java.awt.dnd.DropTargetAdapter
import java.awt.dnd.DropTargetDragEvent
import java.awt.dnd.DropTargetDropEvent
import java.awt.dnd.DropTargetEvent
import java.io.File

/**
 * Fotos y carpetas que se sueltan en cualquier sitio de la ventana, también con una foto abierta (entonces se añaden al Estudio).
 * Va con lo de Java y no con lo de Compose porque aquello acepta lo que propone Windows, que entre carpetas es «Mover»: aquí siempre se copia.
 */
@Composable fun Arrastre(ventana: Window, llegan: (List<Entrada>) -> Unit, c: @Composable () -> Unit) {
    var encima by remember { mutableStateOf(false) }; var aviso by remember { mutableStateOf("") }; val cllegan by rememberUpdatedState(llegan)
    LaunchedEffect(aviso) { if (aviso.isNotEmpty()) { delay(6000); aviso = "" } }
    LaunchedEffect(ventana) {
        Sistema.avisa = { aviso = it }
        val oye = object : DropTargetAdapter() {
            private fun mira(e: DropTargetDragEvent) { if (e.isDataFlavorSupported(DataFlavor.javaFileListFlavor)) { e.acceptDrag(DnDConstants.ACTION_COPY); encima = true } else e.rejectDrag() }
            override fun dragEnter(e: DropTargetDragEvent) = mira(e); override fun dragOver(e: DropTargetDragEvent) = mira(e); override fun dropActionChanged(e: DropTargetDragEvent) = mira(e)
            override fun dragExit(e: DropTargetEvent) { encima = false }
            override fun drop(e: DropTargetDropEvent) {
                encima = false; if (!e.isDataFlavorSupported(DataFlavor.javaFileListFlavor)) { e.rejectDrop(); return }
                e.acceptDrop(DnDConstants.ACTION_COPY); val fs = runCatching { (e.transferable.getTransferData(DataFlavor.javaFileListFlavor) as List<*>).filterIsInstance<File>() }.getOrDefault(emptyList()); e.dropComplete(true); suelta(fs)
            }
            private fun suelta(fs: List<File>) {
                val l = Sistema.lee(fs); val no = fs.count { it.isFile } - l.count { it.carpeta == null }
                aviso = if (l.isEmpty()) "Ahí no hay fotos que Editor 2 pueda abrir (${Sistema.tipos})." else if (no == 1) "Un archivo se ha quedado fuera: Editor 2 abre ${Sistema.tipos}." else if (no > 1) "$no archivos se han quedado fuera: Editor 2 abre ${Sistema.tipos}." else ""
                if (l.isNotEmpty()) cllegan(l)
            }
        }
        // en todas las piezas de la ventana: Compose pone las suyas y, si no, taparían a esta
        fun pon(x: Component) { if (x.dropTarget != null || x is Container) x.dropTarget = DropTarget(x, DnDConstants.ACTION_COPY, oye, true); if (x is Container) x.components.forEach { pon(it) } }
        pon(ventana); delay(1500); pon(ventana)
    }
    Box(Modifier.fillMaxSize()) {
        c()
        if (encima) Box(Modifier.fillMaxSize().background(Color.Black.copy(alpha = 0.6f)).padding(24.dp).border(2.dp, Color.White, RoundedCornerShape(12.dp)), Alignment.TopCenter) { Column(Modifier.padding(top = 90.dp), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(12.dp)) { Dibujo(Dibujos.entra, 44.dp, Color.White); Texto("Suelta aquí tus fotos", 18f, Color.White, FontWeight.SemiBold) } }
        if (aviso.isNotEmpty()) Box(Modifier.align(Alignment.BottomCenter).padding(bottom = 48.dp).clip(CircleShape).background(D.puesto).padding(horizontal = 18.dp, vertical = 10.dp)) { Texto(aviso, 13f, D.texto, lineas = 2) }
    }
}

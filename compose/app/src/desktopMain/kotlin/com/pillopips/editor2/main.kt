package com.pillopips.editor2

import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.input.key.Key
import androidx.compose.ui.input.key.KeyEvent
import androidx.compose.ui.input.key.KeyEventType
import androidx.compose.ui.input.key.isCtrlPressed
import androidx.compose.ui.input.key.isShiftPressed
import androidx.compose.ui.input.key.key
import androidx.compose.ui.input.key.type
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Window
import androidx.compose.ui.window.WindowPosition
import androidx.compose.ui.window.application
import androidx.compose.ui.window.rememberWindowState
import java.awt.Dimension
import java.awt.GraphicsEnvironment
import java.awt.datatransfer.DataFlavor
import java.awt.dnd.DnDConstants
import java.awt.dnd.DropTarget
import java.awt.dnd.DropTargetDropEvent
import java.io.File

/** Los atajos del teclado. Mientras se escribe en un campo, solo los que llevan Ctrl y no son de escribir. */
private fun atajo(e: KeyEvent): Boolean {
    val baja = e.type == KeyEventType.KeyDown
    if (e.key == Key.Escape) { if (baja) { if (Teclado.escribiendo) { Teclado.cancela = true; Teclado.suelta() } else Sistema.atras() }; return true }
    if (e.isCtrlPressed) {
        if (!baja) return false
        val t = when (e.key) { Key.Z -> if (e.isShiftPressed) "rehacer" else "deshacer"; Key.Y -> "rehacer"; Key.S -> "guardar"; Key.O -> "importar"; Key.N -> if (e.isShiftPressed) "carpeta" else return false; Key.A -> "todas"; Key.F -> "buscar"
            Key.Plus, Key.Equals, Key.NumPadAdd -> "mas"; Key.Minus, Key.NumPadSubtract -> "menos"; Key.Zero, Key.NumPad0 -> "ajusta"; else -> return false }
        if (Teclado.escribiendo && t in listOf("deshacer", "rehacer", "todas")) return false
        Sistema.teclas(t); return true
    }
    if (Teclado.escribiendo) return false
    val t = when (e.key) { Key.Spacebar -> if (baja) "comparar" else "soltar"; Key.Delete -> "borrar"; Key.Enter, Key.NumPadEnter -> "abrir"; else -> return false }
    if (baja || t == "soltar") Sistema.teclas(t); return true
}

fun main(args: Array<String>) {
    // solo para las pruebas automáticas de GitHub: capturas del programa manejado solo, y medir con una foto
    System.getenv("EDITOR2_CAPTURAS")?.let { d -> Prueba.corre(File(d), args.map { File(it) }); kotlin.system.exitProcess(0) }
    System.getenv("EDITOR2_PRUEBA")?.let { f -> File(System.getenv("EDITOR2_SALIDA") ?: "medida.txt").writeText(runCatching { val s = Motor.abre(File(f).readBytes(), Sistema.ladoVista); val m = Motor.medidas(s); Medida.corta(s, m[0].toInt(), m[1].toInt()).also { Motor.cierra(s) } }.getOrElse { "FALLO ${it.stackTraceToString()}" }) }
    val sitio = runCatching { GraphicsEnvironment.getLocalGraphicsEnvironment().maximumWindowBounds }.getOrNull()
    application {
        val e = rememberWindowState(position = WindowPosition(Alignment.Center), size = DpSize(minOf(1440, sitio?.width ?: 1440).dp, minOf(900, sitio?.height ?: 900).dp))
        Window({ Sistema.alCerrar(); exitApplication() }, e, title = "Editor 2", icon = remember { runCatching { androidx.compose.ui.graphics.painter.BitmapPainter(Sistema.imagen(Sistema::class.java.getResourceAsStream("/icono.png")!!.readBytes())!!) }.getOrNull() }, onPreviewKeyEvent = { atajo(it) }) {
            var llegan by remember { mutableStateOf(Sistema.lee(args.map { File(it) })) }
            LaunchedEffect(Unit) {
                window.minimumSize = Dimension(480, 560); Sistema.ventana = window.windowHandle
                window.contentPane.dropTarget = object : DropTarget() { override fun drop(e: DropTargetDropEvent) { runCatching { e.acceptDrop(DnDConstants.ACTION_COPY); @Suppress("UNCHECKED_CAST") val l = e.transferable.getTransferData(DataFlavor.javaFileListFlavor) as List<File>; llegan = Sistema.lee(l); e.dropComplete(true) } } }
            }
            App(llegan) { llegan = emptyList() }
        }
    }
}

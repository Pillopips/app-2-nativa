package com.pillopips.editor2

import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.input.key.Key
import androidx.compose.ui.input.key.KeyEventType
import androidx.compose.ui.input.key.isCtrlPressed
import androidx.compose.ui.input.key.isShiftPressed
import androidx.compose.ui.input.key.key
import androidx.compose.ui.input.key.type
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Window
import androidx.compose.ui.window.application
import androidx.compose.ui.window.rememberWindowState
import java.awt.datatransfer.DataFlavor
import java.awt.dnd.DnDConstants
import java.awt.dnd.DropTarget
import java.awt.dnd.DropTargetDropEvent
import java.io.File

fun main(args: Array<String>) {
    // solo para la prueba automática de GitHub: mide con una foto y lo escribe
    System.getenv("EDITOR2_PRUEBA")?.let { f -> File(System.getenv("EDITOR2_SALIDA") ?: "medida.txt").writeText(runCatching { val s = Motor.abre(File(f).readBytes(), Sistema.ladoVista); val m = Motor.medidas(s); Medida.corta(s, m[0].toInt(), m[1].toInt()).also { Motor.cierra(s) } }.getOrElse { "FALLO ${it.stackTraceToString()}" }) }
    application {
        Window(::exitApplication, rememberWindowState(size = DpSize(1360.dp, 860.dp)), title = "Editor 2", icon = remember { runCatching { androidx.compose.ui.graphics.painter.BitmapPainter(Sistema.imagen(Sistema::class.java.getResourceAsStream("/icono.png")!!.readBytes())!!) }.getOrNull() }, onPreviewKeyEvent = { e ->
            val baja = e.type == KeyEventType.KeyDown
            when {
                e.key == Key.Escape && baja -> { Sistema.atras(); true }
                e.isCtrlPressed && e.key == Key.Z && baja -> { Sistema.teclas(if (e.isShiftPressed) "rehacer" else "deshacer"); true }
                e.isCtrlPressed && e.key == Key.Y && baja -> { Sistema.teclas("rehacer"); true }
                e.isCtrlPressed && e.key == Key.S && baja -> { Sistema.teclas("guardar"); true }
                else -> false
            }
        }) {
            var llegan by remember { mutableStateOf(Sistema.lee(args.map { File(it) }.filter { it.isFile })) }
            LaunchedEffect(Unit) { window.contentPane.dropTarget = object : DropTarget() { override fun drop(e: DropTargetDropEvent) { runCatching { e.acceptDrop(DnDConstants.ACTION_COPY); @Suppress("UNCHECKED_CAST") val l = e.transferable.getTransferData(DataFlavor.javaFileListFlavor) as List<File>; llegan = Sistema.lee(l); e.dropComplete(true) } } } }
            App(llegan) { llegan = emptyList() }
        }
    }
}

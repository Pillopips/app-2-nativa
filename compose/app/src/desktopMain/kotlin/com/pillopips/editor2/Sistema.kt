package com.pillopips.editor2

import androidx.compose.runtime.Composable
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asSkiaBitmap
import androidx.compose.ui.graphics.toComposeImageBitmap
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.jetbrains.skia.ColorAlphaType
import org.jetbrains.skia.ColorType
import org.jetbrains.skia.EncodedImageFormat
import org.jetbrains.skia.Image
import org.jetbrains.skia.ImageInfo
import org.jetbrains.skia.Rect
import org.jetbrains.skia.SamplingMode
import org.jetbrains.skia.Surface
import java.awt.Desktop
import java.awt.FileDialog
import java.awt.Frame
import java.io.File
import java.nio.ByteBuffer

/** Lo que cambia entre Android y PC. */
object Sistema {
    const val escritorio = true; const val pista = "Haz clic o arrastra aquí tus fotos"; const val compartirTexto = "Guardar como…"; const val guardarTexto = "Guardar en Imágenes"
    val version: String = System.getProperty("jpackage.app-version") ?: "desarrollo"
    val aparato get() = "${System.getProperty("os.name")} · ${Runtime.getRuntime().availableProcessors()} hilos"
    const val ladoVista = 2048
    var teclas: (String) -> Unit = {}
    val extensiones = listOf("jpg", "jpeg", "png", "webp", "tif", "tiff")
    fun cargaMotor() { val n = System.mapLibraryName("editor2"); val d = System.getProperty("compose.application.resources.dir") ?: System.getProperty("editor2.motor") ?: "."; System.load(File(d, n).absolutePath) }
    fun carpeta(): File = File(System.getenv("EDITOR2_CARPETA") ?: System.getenv("LOCALAPPDATA")?.let { "$it/Editor 2 datos" } ?: "${System.getProperty("user.home")}/.editor2").apply { mkdirs() }

    fun prepara(b: ByteArray) = b
    fun imagen(b: ByteBuffer, w: Int, h: Int): ImageBitmap { val a = ByteArray(w * h * 4); b.position(0); b.get(a); b.clear(); return Image.makeRaster(ImageInfo(w, h, ColorType.RGBA_8888, ColorAlphaType.OPAQUE), a, w * 4).toComposeImageBitmap() }
    fun imagen(b: ByteArray): ImageBitmap? = runCatching { Image.makeFromEncoded(b).toComposeImageBitmap() }.getOrNull()
    fun jpg(i: ImageBitmap, lado: Int): ByteArray { val k = minOf(1f, lado.toFloat() / maxOf(i.width, i.height)); val s = Surface.makeRasterN32Premul((i.width * k).toInt().coerceAtLeast(1), (i.height * k).toInt().coerceAtLeast(1)); s.canvas.drawImageRect(Image.makeFromBitmap(i.asSkiaBitmap()), Rect.makeWH(i.width.toFloat(), i.height.toFloat()), Rect.makeWH(s.width.toFloat(), s.height.toFloat()), SamplingMode.MITCHELL, null, true); return s.makeImageSnapshot().encodeToData(EncodedImageFormat.JPEG, 82)!!.bytes }

    fun lee(fs: List<File>) = fs.filter { it.extension.lowercase() in extensiones }.map { Entrada(it.name, it.readBytes()) }
    @Composable fun selector(f: (List<Entrada>) -> Unit): () -> Unit { val a = rememberCoroutineScope(); return { a.launch { val l = withContext(Dispatchers.IO) { val d = FileDialog(null as Frame?, "Elige tus fotos", FileDialog.LOAD); d.isMultipleMode = true; d.file = extensiones.joinToString(";") { "*.$it" }; d.isVisible = true; lee(d.files.toList()) }; if (l.isNotEmpty()) f(l) } } }
    @Composable fun Atras(si: Boolean, f: () -> Unit) { if (si) atras = f }
    var atras: () -> Unit = {}

    fun guarda(b: ByteArray, n: String): String = runCatching {
        val d = File(System.getProperty("user.home"), "Pictures/Editor 2").apply { mkdirs() }; var f = File(d, n); var k = 2; while (f.exists()) f = File(d, "${n.substringBeforeLast('.')} (${k++}).${n.substringAfterLast('.')}"); f.writeBytes(b); "Guardada en Imágenes › Editor 2 › ${f.name}"
    }.getOrElse { "No se pudo guardar: ${it.message}" }
    fun comparte(b: ByteArray, n: String): String = runCatching { val d = FileDialog(null as Frame?, "Guardar como", FileDialog.SAVE); d.file = n; d.isVisible = true; val f = d.files.firstOrNull() ?: return ""; f.writeBytes(b); "Guardada en ${f.name}" }.getOrElse { "No se pudo guardar: ${it.message}" }
}

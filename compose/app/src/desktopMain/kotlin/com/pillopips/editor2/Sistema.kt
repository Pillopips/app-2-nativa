package com.pillopips.editor2

import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.ScrollState
import androidx.compose.foundation.ScrollbarStyle
import androidx.compose.foundation.TooltipArea
import androidx.compose.foundation.VerticalScrollbar
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.lazy.LazyListState
import androidx.compose.foundation.lazy.grid.LazyGridState
import androidx.compose.foundation.rememberScrollbarAdapter
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asSkiaBitmap
import androidx.compose.ui.graphics.toComposeImageBitmap
import androidx.compose.ui.unit.dp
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
    val extensiones = listOf("jpg", "jpeg", "heic", "heif", "hif", "avif", "png", "webp", "tif", "tiff") + RAWS
    /** Para decirlo cuando algo se queda fuera. */
    const val tipos = "JPG, HEIC, PNG, WebP, AVIF, TIFF y RAW"; var avisa: (String) -> Unit = {}
    fun cargaMotor() { val n = System.mapLibraryName("editor2"); val d = System.getProperty("compose.application.resources.dir") ?: System.getProperty("editor2.motor") ?: "."; System.load(File(d, n).absolutePath) }
    fun carpeta(): File = File(System.getenv("EDITOR2_CARPETA") ?: System.getenv("LOCALAPPDATA")?.let { "$it/Editor 2 datos" } ?: "${System.getProperty("user.home")}/.editor2").apply { mkdirs() }

    fun prepara(b: ByteArray) = b
    fun imagen(b: ByteBuffer, w: Int, h: Int): ImageBitmap { val a = ByteArray(w * h * 4); b.position(0); b.get(a); b.clear(); return Image.makeRaster(ImageInfo(w, h, ColorType.RGBA_8888, ColorAlphaType.OPAQUE), a, w * 4).toComposeImageBitmap() }
    fun imagen(b: ByteArray): ImageBitmap? = runCatching { Image.makeFromEncoded(b).toComposeImageBitmap() }.getOrNull()
    fun jpg(i: ImageBitmap, lado: Int): ByteArray { val k = minOf(1f, lado.toFloat() / maxOf(i.width, i.height)); val s = Surface.makeRasterN32Premul((i.width * k).toInt().coerceAtLeast(1), (i.height * k).toInt().coerceAtLeast(1)); s.canvas.drawImageRect(Image.makeFromBitmap(i.asSkiaBitmap()), Rect.makeWH(i.width.toFloat(), i.height.toFloat()), Rect.makeWH(s.width.toFloat(), s.height.toFloat()), SamplingMode.MITCHELL, null, true); return s.makeImageSnapshot().encodeToData(EncodedImageFormat.JPEG, 82)!!.bytes }

    private fun deArchivo(f: File, carpeta: String? = null) = Entrada(f.name, carpeta, Estudio.fecha(f.lastModified())) { f.readBytes() }
    private fun vale(f: File) = f.isFile && f.extension.lowercase() in extensiones
    /** Las fotos de una carpeta del PC, por nombre. Solo si no tiene ninguna suelta mira en las de dentro (así las copia el iPhone: por meses). */
    fun deCarpeta(d: File): List<Entrada> {
        fun de(x: File): List<File> = (x.listFiles() ?: emptyArray()).filter { vale(it) }.sortedBy { it.name.lowercase() }
        val n = d.name.ifEmpty { "Fotos" }
        val fs = de(d).ifEmpty { d.walkTopDown().maxDepth(3).filter { it.isDirectory && it != d }.sortedBy { it.path.lowercase() }.toList().flatMap { de(it) } }
        return fs.map { deArchivo(it, n) }
    }
    fun lee(fs: List<File>) = fs.flatMap { if (it.isDirectory) deCarpeta(it) else if (vale(it)) listOf(deArchivo(it)) else emptyList() }
    @Composable fun selector(f: (List<Entrada>) -> Unit): () -> Unit { val a = rememberCoroutineScope(); return { a.launch { val l = withContext(Dispatchers.IO) { val d = FileDialog(null as Frame?, "Elige tus fotos", FileDialog.LOAD); d.isMultipleMode = true; d.file = extensiones.joinToString(";") { "*.$it" }; d.isVisible = true; lee(d.files.toList()) }; if (l.isNotEmpty()) f(l) } } }
    @Composable fun selectorArchivos(f: (List<Entrada>) -> Unit): () -> Unit = selector(f)
    @Composable fun selectorUna(f: (Entrada) -> Unit): () -> Unit { val a = rememberCoroutineScope(); val cf by rememberUpdatedState(f); return { a.launch { val l = withContext(Dispatchers.IO) { val d = FileDialog(null as Frame?, "Elige una foto", FileDialog.LOAD); d.file = extensiones.joinToString(";") { "*.$it" }; d.isVisible = true; lee(d.files.toList()) }; l.firstOrNull()?.let { cf(it) } } } }
    /** La ventana de Windows de «elegir carpeta» (la abre el motor: Java solo trae la suya, muy antigua). */
    @Composable fun selectorCarpeta(f: (List<Entrada>) -> Unit): () -> Unit { val a = rememberCoroutineScope(); val cf by rememberUpdatedState(f); return { a.launch { val l = withContext(Dispatchers.IO) { runCatching { Motor.eligeCarpeta(ventana, "Elige la carpeta que quieres añadir")?.let { deCarpeta(File(it)) } }.getOrNull() }; if (l != null) { if (l.isEmpty()) avisa("En esa carpeta no hay fotos que Editor 2 pueda abrir ($tipos).") else cf(l) } } } }
    var ventana = 0L; var alCerrar: () -> Unit = {}

    /** Qué hace Esc: lo último que se haya abierto. */
    private val pila = mutableListOf<() -> Unit>()
    @Composable fun Atras(si: Boolean, f: () -> Unit) { val cf by rememberUpdatedState(f); if (si) DisposableEffect(Unit) { val g: () -> Unit = { cf() }; pila.add(g); onDispose { pila.remove(g) } } }
    @Composable fun Despierta(si: Boolean) {}
    // compartir varias solo está en el móvil
    fun paraCompartir() = File(carpeta(), "compartir").apply { mkdirs() }
    fun comparte(fs: List<File>): String = ""
    fun atras() { pila.lastOrNull()?.invoke() }

    @OptIn(ExperimentalFoundationApi::class)
    @Composable fun Pista(t: String, m: Modifier = Modifier, c: @Composable () -> Unit) = TooltipArea({ Box(Modifier.widthIn(max = 280.dp).background(D.encima, RoundedCornerShape(6.dp)).border(1.dp, D.pista, RoundedCornerShape(6.dp)).padding(horizontal = 10.dp, vertical = 6.dp)) { Texto(t, 12f, D.texto, lineas = 4) } }, m, 650, content = c)
    private val barra = ScrollbarStyle(32.dp, 8.dp, RoundedCornerShape(4.dp), 200, D.pista, D.no)
    private fun Modifier.barra() = fillMaxHeight().padding(2.dp)
    @Composable fun BarraScroll(s: ScrollState, m: Modifier) = VerticalScrollbar(rememberScrollbarAdapter(s), m.barra(), style = barra)
    @Composable fun BarraScroll(s: LazyListState, m: Modifier) = VerticalScrollbar(rememberScrollbarAdapter(s), m.barra(), style = barra)
    @Composable fun BarraScroll(s: LazyGridState, m: Modifier) = VerticalScrollbar(rememberScrollbarAdapter(s), m.barra(), style = barra)

    fun guarda(b: ByteArray, n: String): String = runCatching {
        val d = File(System.getProperty("user.home"), "Pictures/Editor 2").apply { mkdirs() }; var f = File(d, n); var k = 2; while (f.exists()) f = File(d, "${n.substringBeforeLast('.')} (${k++}).${n.substringAfterLast('.')}"); f.writeBytes(b); "Guardada en Imágenes › Editor 2 › ${f.name}"
    }.getOrElse { "No se pudo guardar: ${it.message}" }
    fun comparte(b: ByteArray, n: String): String = runCatching { val d = FileDialog(null as Frame?, "Guardar como", FileDialog.SAVE); d.file = n; d.isVisible = true; val f = d.files.firstOrNull() ?: return ""; f.writeBytes(b); "Guardada en ${f.name}" }.getOrElse { "No se pudo guardar: ${it.message}" }
}

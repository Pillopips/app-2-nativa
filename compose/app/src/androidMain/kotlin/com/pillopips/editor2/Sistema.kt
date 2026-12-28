package com.pillopips.editor2

import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ColorSpace
import android.graphics.ImageDecoder
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import android.provider.OpenableColumns
import androidx.activity.compose.BackHandler
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.ScrollState
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.lazy.LazyListState
import androidx.compose.foundation.lazy.grid.LazyGridState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asAndroidBitmap
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.platform.LocalView
import androidx.core.content.FileProvider
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.io.ByteArrayOutputStream
import java.io.File
import java.nio.ByteBuffer
import java.nio.ByteOrder

/** Lo que cambia entre Android y PC. */
object Sistema {
    lateinit var app: Context
    const val escritorio = false; const val pista = "Toca para elegirla de tu galería"; const val compartirTexto = "Compartir"; const val guardarTexto = "Guardar en la galería"
    val version: String get() = app.packageManager.getPackageInfo(app.packageName, 0).versionName ?: ""
    val aparato get() = "${Build.MANUFACTURER} ${Build.MODEL} · Android ${Build.VERSION.RELEASE}"
    val ladoVista: Int get() { val d = app.resources.displayMetrics; return (maxOf(d.widthPixels, d.heightPixels) * 0.75f).toInt().coerceIn(1200, 1800) }
    var teclas: (String) -> Unit = {}
    fun cargaMotor() = System.loadLibrary("editor2")
    fun carpeta(): File = app.filesDir

    /** Lo que no abre el motor (HEIC…) lo abre Android y pasa ya en píxeles. */
    fun prepara(b: ByteArray): ByteArray {
        val jpg = b.size > 3 && b[0] == 0xff.toByte() && b[1] == 0xd8.toByte(); val png = b.size > 4 && b[1] == 'P'.code.toByte() && b[2] == 'N'.code.toByte(); val webp = b.size > 12 && b[8] == 'W'.code.toByte() && b[9] == 'E'.code.toByte()
        if (jpg || png || webp || Motor.esRaw(b)) return b
        val p3 = ColorSpace.get(ColorSpace.Named.DISPLAY_P3)
        val bm = ImageDecoder.decodeBitmap(ImageDecoder.createSource(ByteBuffer.wrap(b))) { d, _, _ -> d.allocator = ImageDecoder.ALLOCATOR_SOFTWARE; d.setTargetColorSpace(p3) }.let { if (it.config == Bitmap.Config.ARGB_8888) it else it.copy(Bitmap.Config.ARGB_8888, false) }
        val o = ByteBuffer.allocate(16 + bm.width * bm.height * 4).order(ByteOrder.LITTLE_ENDIAN); o.put("E2PX".toByteArray()).putInt(bm.width).putInt(bm.height).putInt(if (bm.colorSpace == p3) 1 else 0); bm.copyPixelsToBuffer(o); bm.recycle(); return o.array()
    }
    fun imagen(b: ByteBuffer, w: Int, h: Int): ImageBitmap { b.position(0); b.limit(w * h * 4); val m = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888); m.copyPixelsFromBuffer(b); b.clear(); return m.asImageBitmap() }
    fun imagen(b: ByteArray): ImageBitmap? = BitmapFactory.decodeByteArray(b, 0, b.size)?.asImageBitmap()
    fun jpg(i: ImageBitmap, lado: Int): ByteArray { val b = i.asAndroidBitmap(); val k = minOf(1f, lado.toFloat() / maxOf(b.width, b.height)); val o = ByteArrayOutputStream(); Bitmap.createScaledBitmap(b, (b.width * k).toInt().coerceAtLeast(1), (b.height * k).toInt().coerceAtLeast(1), true).compress(Bitmap.CompressFormat.JPEG, 82, o); return o.toByteArray() }

    fun lee(u: Uri): Entrada? = runCatching { val r = app.contentResolver; val n = r.query(u, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use { if (it.moveToFirst()) it.getString(0) else null } ?: "foto.jpg"; Entrada(n) { r.openInputStream(u)!!.use { it.readBytes() } } }.getOrNull()
    @Composable fun selector(f: (List<Entrada>) -> Unit): () -> Unit {
        val a = rememberCoroutineScope(); val l = rememberLauncherForActivityResult(ActivityResultContracts.PickMultipleVisualMedia(50)) { us -> if (us.isNotEmpty()) a.launch { f(withContext(Dispatchers.IO) { us.mapNotNull { lee(it) } }) } }
        return { l.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)) }
    }
    /** Los archivos del móvil: la galería no siempre enseña los RAW. Lo que no sea una foto se queda fuera. */
    @Composable fun selectorArchivos(f: (List<Entrada>) -> Unit): () -> Unit {
        val a = rememberCoroutineScope(); val l = rememberLauncherForActivityResult(ActivityResultContracts.OpenMultipleDocuments()) { us -> if (us.isNotEmpty()) a.launch { f(withContext(Dispatchers.IO) { us.mapNotNull { lee(it) }.map { e -> Entrada(e.nombre) { e.lee().also { if (!esFoto(it)) { dice("«${e.nombre}» no es una foto que Editor 2 pueda abrir"); error("no es una foto") } } } } }) } }
        return { l.launch(arrayOf("image/*", "application/octet-stream")) }
    }
    private fun dice(t: String) = android.os.Handler(android.os.Looper.getMainLooper()).post { android.widget.Toast.makeText(app, t, android.widget.Toast.LENGTH_LONG).show() }
    private fun esFoto(b: ByteArray) = Motor.esRaw(b) || BitmapFactory.Options().let { it.inJustDecodeBounds = true; BitmapFactory.decodeByteArray(b, 0, b.size, it); it.outWidth > 0 }
    @Composable fun selectorUna(f: (Entrada) -> Unit): () -> Unit {
        val a = rememberCoroutineScope(); val cf by rememberUpdatedState(f); val l = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { u -> if (u != null) a.launch { withContext(Dispatchers.IO) { lee(u) }?.let { cf(it) } } }
        return { l.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)) }
    }
    @Composable fun Atras(si: Boolean, f: () -> Unit) = BackHandler(si, f)
    /** Que la pantalla no se apague mientras se guardan varias fotos. */
    @Composable fun Despierta(si: Boolean) { val v = LocalView.current; DisposableEffect(si) { v.keepScreenOn = si; onDispose { v.keepScreenOn = false } } }
    var alCerrar: () -> Unit = {}
    // cosas de la ventana ancha del PC, que aquí no hay
    @Composable fun selectorCarpeta(f: (List<Entrada>) -> Unit): () -> Unit = {}
    @Composable fun Pista(t: String, m: Modifier = Modifier, c: @Composable () -> Unit) = Box(m) { c() }
    @Composable fun BarraScroll(s: ScrollState, m: Modifier) {}
    @Composable fun BarraScroll(s: LazyListState, m: Modifier) {}
    @Composable fun BarraScroll(s: LazyGridState, m: Modifier) {}

    private fun mime(n: String) = if (n.endsWith("png")) "image/png" else "image/jpeg"
    fun guarda(b: ByteArray, n: String): String = runCatching {
        val r = app.contentResolver; val v = ContentValues().apply { put(MediaStore.Images.Media.DISPLAY_NAME, n); put(MediaStore.Images.Media.MIME_TYPE, mime(n)); put(MediaStore.Images.Media.RELATIVE_PATH, "Pictures/Editor 2"); put(MediaStore.Images.Media.IS_PENDING, 1) }
        val u = r.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, v)!!; r.openOutputStream(u)!!.use { it.write(b) }; r.update(u, ContentValues().apply { put(MediaStore.Images.Media.IS_PENDING, 0) }, null, null); "Guardada en la galería (${"%.1f".format(b.size / 1048576f).replace('.', ',')} MB)"
    }.getOrElse { "No se pudo guardar: ${it.message}" }
    /** La carpeta, vacía, donde se dejan las fotos que se van a compartir. */
    fun paraCompartir() = File(app.cacheDir, "compartir").apply { deleteRecursively(); mkdirs() }
    fun comparte(fs: List<File>): String = runCatching {
        val us = ArrayList(fs.map { FileProvider.getUriForFile(app, "com.pillopips.editor2.archivos", it) }); val i = if (us.size == 1) Intent(Intent.ACTION_SEND).putExtra(Intent.EXTRA_STREAM, us[0]) else Intent(Intent.ACTION_SEND_MULTIPLE).putParcelableArrayListExtra(Intent.EXTRA_STREAM, us)
        // el permiso para leerlas va también en `clipData`: sin él, algunas apps solo abren la primera
        i.setType(mime(fs[0].name)).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION); i.clipData = android.content.ClipData.newRawUri(null, us[0]).also { c -> us.drop(1).forEach { c.addItem(android.content.ClipData.Item(it)) } }
        app.startActivity(Intent.createChooser(i, null).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)); ""
    }.getOrElse { "No se pudo compartir: ${it.message}" }
    fun comparte(b: ByteArray, n: String): String = runCatching {
        val d = paraCompartir(); val f = File(d, n); f.writeBytes(b); val u = FileProvider.getUriForFile(app, "com.pillopips.editor2.archivos", f)
        app.startActivity(Intent.createChooser(Intent(Intent.ACTION_SEND).setType(mime(n)).putExtra(Intent.EXTRA_STREAM, u).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION), null).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)); ""
    }.getOrElse { "No se pudo compartir: ${it.message}" }
}

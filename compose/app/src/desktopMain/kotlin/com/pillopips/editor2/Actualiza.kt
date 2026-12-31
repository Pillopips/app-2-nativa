package com.pillopips.editor2

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import org.json.JSONObject
import java.io.File
import java.net.HttpURLConnection
import java.net.URL
import java.net.URLConnection
import java.security.MessageDigest
import java.util.concurrent.TimeUnit

/**
 * Editor 2 para Windows se actualiza solo. Al abrirse lee de GitHub un archivo pequeño (Editor2-Windows.json: versión, tamaño y huella) y no envía nada.
 * Si se acepta, baja el instalador, comprueba tamaño y huella, y se lo pasa a editor2.iss con /ACTUALIZA=si: ese prepara la versión nueva en una carpeta
 * aparte con la app abierta y solo al final la cierra (lo que haya a medias se guarda como borrador), cambia una por otra y la vuelve a abrir.
 */
object Actualiza {
    enum class Fase { NADA, HAY, BAJA, COMPRUEBA, ESPERA, INSTALA, FALLO, HECHO }
    class Nueva(val version: String, val bytes: Long, val huella: String)
    class Aviso(t: String) : Exception(t)

    private const val SITIO = "https://github.com/Pillopips/app-2-nativa/releases/download/android-pc-latest/Editor2-Windows"
    /** Solo para las pruebas de GitHub: «dirección del .json|dirección del .exe|archivo donde apuntar las fases». */
    var sitios: List<String>? = System.getenv("EDITOR2_ACTUALIZA")?.split('|')
    var mia = Sistema.version
    var lanza: (File) -> Process = { f ->
        ProcessBuilder(f.path, "/VERYSILENT", "/SUPPRESSMSGBOXES", "/NORESTART", "/ACTUALIZA=si", "/LOG=${File(dir, "instalador.log").path}").directory(dir).redirectErrorStream(true).redirectOutput(ProcessBuilder.Redirect.DISCARD)
            .also { p -> p.environment().keys.removeAll { it.startsWith("_JPACKAGE") } }.start()
    }

    var fase by mutableStateOf(Fase.NADA); private set
    var nueva by mutableStateOf<Nueva?>(null); private set
    var llevados by mutableStateOf(0L); private set
    var fallo by mutableStateOf(""); private set
    /** Lo que se contesta a «Buscar actualizaciones». */
    var respuesta by mutableStateOf(""); private set

    private val dir get() = File(Sistema.carpeta(), "actualizacion").apply { mkdirs() }
    /** A qué versión se estaba pasando: al volver a abrirse se sabe si ha salido bien. */
    private val marca get() = File(dir, "pendiente.txt")
    private val ambito = CoroutineScope(SupervisorJob() + Dispatchers.IO)
    @Volatile private var cancela = false
    private val ocupada get() = fase in listOf(Fase.BAJA, Fase.COMPRUEBA, Fase.ESPERA, Fase.INSTALA)
    private val sePuede get() = Regex("\\d+(\\.\\d+)+").matches(mia) && (sitios != null || System.getProperty("os.name").startsWith("Windows"))

    private fun pon(f: Fase) { fase = f; sitios?.getOrNull(2)?.let { runCatching { File(it).appendText("$f${if (f == Fase.FALLO) " $fallo" else ""}\n") } } }
    private fun falla(t: String) { fallo = t; pon(Fase.FALLO) }
    /** 0.10.0 se lee «0.10». */
    fun corta(v: String) = if (v.count { it == '.' } > 1) v.removeSuffix(".0") else v
    fun esMayor(a: String, b: String): Boolean { val x = a.split('.').map { it.toInt() }; val y = b.split('.').map { it.toInt() }; for (i in 0 until maxOf(x.size, y.size)) { val d = x.getOrElse(i) { 0 } - y.getOrElse(i) { 0 }; if (d != 0) return d > 0 }; return false }

    private fun conecta(u: String): URLConnection = URL(u).openConnection().apply {
        connectTimeout = 15_000; readTimeout = 30_000; useCaches = false; setRequestProperty("User-Agent", "Editor2"); setRequestProperty("Accept", "*/*")
        if (this is HttpURLConnection && responseCode != 200) { disconnect(); throw java.io.IOException("respuesta $responseCode") }
    }
    private fun lee(): Nueva {
        val j = JSONObject(conecta(sitios?.get(0) ?: "$SITIO.json").getInputStream().use { it.readNBytes(20_000) }.decodeToString()); val n = Nueva(j.getString("version"), j.getLong("bytes"), j.getString("sha256").lowercase())
        require(Regex("\\d+(\\.\\d+)+").matches(n.version) && Regex("[0-9a-f]{64}").matches(n.huella) && n.bytes > 0); return n
    }
    private fun huella(f: File): String { val d = MessageDigest.getInstance("SHA-256"); f.inputStream().use { e -> val b = ByteArray(1 shl 16); while (true) { val k = e.read(b); if (k < 0) break; d.update(b, 0, k) } }; return d.digest().joinToString("") { "%02x".format(it) } }

    /** Al abrir la app: dice cómo fue la última actualización y mira si hay otra. Sin internet no dice nada. */
    fun alAbrir() { if (!sePuede) return; ambito.launch {
        val iba = runCatching { marca.readText().trim() }.getOrNull(); marca.delete()
        if (iba == mia) pon(Fase.HECHO) else if (iba != null && iba.isNotEmpty()) { falla("No se ha podido actualizar a la ${corta(iba)}. Sigues con la ${corta(mia)}, tal como estaba."); return@launch }
        // lo que dejó la última vez; el instalador puede seguir cerrándose, y entonces se borra al abrir la siguiente
        runCatching { dir.listFiles()?.filter { it.extension == "exe" && System.currentTimeMillis() - it.lastModified() > 120_000 }?.forEach { it.delete() } }
        delay(1500); mira(false)
    } }

    fun mira(aMano: Boolean) { if (ocupada) return
        if (!sePuede) { respuesta = "Esta copia no se puede actualizar sola."; return }
        if (aMano) respuesta = "Buscando…"
        ambito.launch { val r = runCatching { lee() }; if (ocupada) return@launch
            r.onSuccess { n -> if (esMayor(n.version, mia)) { nueva = n; respuesta = "Hay una versión nueva: la ${corta(n.version)}."; pon(Fase.HAY) } else respuesta = "Ya tienes la última versión." }
                .onFailure { respuesta = "No se ha podido mirar. Comprueba que hay internet y prueba otra vez."; if (sitios != null) println("ACTUALIZA $it") } }
    }
    fun ahoraNo() { if (!ocupada) { pon(Fase.NADA); respuesta = "" } }
    fun para() { cancela = true }

    fun actualiza() { if (ocupada) return; cancela = false; llevados = 0; pon(Fase.BAJA)
        ambito.launch {
            try {
                // se vuelve a leer: puede haber salido otra desde que se abrió la app
                val n = lee(); if (!esMayor(n.version, mia)) { respuesta = "Ya tienes la última versión."; pon(Fase.NADA); return@launch }; nueva = n
                val f = baja(n)
                // si se están guardando o importando fotos, se espera a que acabe
                if (Mesa.enMarcha > 0) { pon(Fase.ESPERA); while (Mesa.enMarcha > 0) { if (cancela) throw Aviso(""); delay(200) } }
                marca.writeText(n.version); pon(Fase.INSTALA)
                // cuando va bien no se pasa de aquí: el instalador cierra la app
                val p = lanza(f); val acaba = p.waitFor(5, TimeUnit.MINUTES); marca.delete(); if (acaba) f.delete()
                throw Aviso("No se ha podido instalar. Sigues con la ${corta(mia)}, tal como estaba.")
            } catch (e: Aviso) { if (cancela) { cancela = false; pon(Fase.NADA); respuesta = "" } else falla(e.message!!) }
            catch (e: Exception) { if (sitios != null) println("ACTUALIZA $e"); val i = fase == Fase.INSTALA; runCatching { marca.delete() }; falla("${if (i) "Windows no ha dejado abrir el instalador" else "No se ha podido descargar"}. Sigues con la ${corta(mia)}, tal como estaba.") }
        }
    }
    private fun baja(n: Nueva): File {
        dir.listFiles()?.filter { it.extension == "exe" }?.forEach { it.delete() }; val f = File.createTempFile("Editor2-${n.version}-", ".exe", dir); var bien = false
        try {
            conecta(sitios?.get(1) ?: "$SITIO.exe").getInputStream().use { e -> f.outputStream().use { s -> val b = ByteArray(1 shl 16); var t = 0L; while (true) { if (cancela) throw Aviso(""); val k = e.read(b); if (k < 0) break; t += k; if (t > n.bytes) break; s.write(b, 0, k); llevados = t } } }
            pon(Fase.COMPRUEBA); if (f.length() != n.bytes || huella(f) != n.huella) throw Aviso("La descarga no ha llegado bien y se ha borrado. Sigues con la ${corta(mia)}, tal como estaba.")
            bien = true; return f
        } finally { if (!bien) f.delete() }
    }
}

/** La app con el aviso de actualización encima. */
@Composable fun Raiz(llegan: List<Entrada> = emptyList(), listo: () -> Unit = {}) = BoxWithConstraints(Modifier.fillMaxSize()) {
    App(llegan, listo); val a = Actualiza; val v = a.nueva?.let { a.corta(it.version) } ?: ""; val ancha = maxWidth >= ANCHA.dp
    LaunchedEffect(a.fase) { if (a.fase == Actualiza.Fase.HECHO) { delay(8000); a.ahoraNo() } }
    val sitio = Modifier.align(if (ancha) Alignment.BottomEnd else Alignment.BottomCenter).padding(end = if (ancha) 16.dp else 0.dp, bottom = if (ancha) 16.dp else 98.dp)
    when (a.fase) {
        Actualiza.Fase.NADA -> {}
        // tapa la app: así no se empieza nada nuevo justo antes de cerrarse
        Actualiza.Fase.INSTALA -> Hoja({}) { Texto("Instalando la $v…", 17f, peso = FontWeight.Bold); Texto("Editor 2 se cerrará y se volverá a abrir solo en menos de un minuto. Tus fotos, ediciones y ajustes se quedan como están.", 13f, D.apagado, lineas = 4, renglon = 19f, m = Modifier.padding(top = 10.dp)) }
        Actualiza.Fase.HAY -> Tarjeta(sitio, "Hay una versión nueva: la $v", "Tienes la ${a.corta(a.mia)}. Tus fotos y ediciones no se tocan.") { BotonTexto("Ahora no") { a.ahoraNo() }; BotonBlanco("Actualizar") { a.actualiza() } }
        Actualiza.Fase.BAJA -> { val t = a.nueva?.bytes ?: 1L; Tarjeta(sitio, "Descargando la $v", "${a.llevados / 1_000_000} de ${t / 1_000_000} MB", (a.llevados.toFloat() / t).coerceIn(0f, 1f)) { BotonTexto("Cancelar") { a.para() } } }
        Actualiza.Fase.COMPRUEBA -> Tarjeta(sitio, "Comprobando la descarga…", null, 1f)
        Actualiza.Fase.ESPERA -> Tarjeta(sitio, "La $v está lista", "Se instalará en cuanto acaben de guardarse las fotos.") { BotonTexto("Cancelar") { a.para() } }
        Actualiza.Fase.FALLO -> Tarjeta(sitio, "No se ha actualizado", a.fallo) { BotonTexto("Ahora no") { a.ahoraNo() }; BotonBlanco("Volver a intentarlo") { a.actualiza() } }
        Actualiza.Fase.HECHO -> Tarjeta(sitio, "Editor 2 se ha actualizado a la ${a.corta(a.mia)}", null) { BotonTexto("Vale") { a.ahoraNo() } }
    }
}
@Composable private fun Tarjeta(m: Modifier, t: String, d: String?, parte: Float? = null, botones: (@Composable RowScope.() -> Unit)? = null) =
    Column(m.width(348.dp).clip(RoundedCornerShape(10.dp)).background(D.bloque).border(1.dp, D.pista, RoundedCornerShape(10.dp)).toca {}.padding(16.dp)) {
        Texto(t, 14f, D.texto, FontWeight.SemiBold, lineas = 2); if (d != null) Texto(d, 13f, D.apagado, lineas = 4, renglon = 18f, m = Modifier.padding(top = 6.dp))
        if (parte != null) Box(Modifier.padding(top = 12.dp).fillMaxWidth().height(4.dp).clip(CircleShape).background(D.pista)) { Box(Modifier.fillMaxWidth(parte).fillMaxHeight().background(D.blanco)) }
        if (botones != null) Row(Modifier.fillMaxWidth().padding(top = 14.dp), Arrangement.spacedBy(8.dp, Alignment.End), Alignment.CenterVertically, botones)
    }
/** En la información de la app. */
@Composable fun BuscaActualizaciones() = Row(Modifier.padding(top = 16.dp), Arrangement.spacedBy(12.dp), Alignment.CenterVertically) { BotonTexto("Buscar actualizaciones", base = D.boton) { Actualiza.mira(true) }; Texto(Actualiza.respuesta, 13f, D.apagado, lineas = 3, m = Modifier.weight(1f)) }

package com.pillopips.editor2

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.graphics.ImageBitmap
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.text.Collator
import java.time.Instant
import java.time.ZoneId
import java.time.format.DateTimeFormatter
import java.util.Locale
import java.util.UUID

/** Una foto que llega: los bytes se leen al guardarla, no antes (una carpeta entera no cabe en memoria). `carpeta` = la carpeta del PC de la que viene. */
class Entrada(val nombre: String, val carpeta: String? = null, val fecha: Long = 0, val lee: () -> ByteArray)
/** `fecha` = cuándo se hizo la foto, como 20261224183000 (0 = sin mirar). */
/** Las terminaciones de los RAW. */
val RAWS = listOf("dng", "cr2", "cr3", "nef", "nrw", "arw", "sr2", "srf", "raf", "orf", "rw2", "rwl", "pef", "srw", "3fr", "fff", "iiq", "erf", "mrw", "dcr", "kdc", "mef", "mos")

class FotoGuardada(val id: String, val nombre: String, edicion: Edicion, carpeta: String? = null, var fecha: Long = 0) { var edicion = mutableStateOf(edicion); var carpeta by mutableStateOf(carpeta)
    /** ¿Lleva algo pintado con el pincel? (va en su propio archivo) */
    var pintada by mutableStateOf(false)
    val raw = nombre.substringAfterLast('.', "").lowercase() in RAWS
    /** Tal como se importó. */
    val limpia get() = edicion.value.limpia && !pintada }
class Formula(val nombre: String, val edicion: Edicion)

/** Las fotos importadas, con su edición y su miniatura, en la carpeta de la app. El original no se toca nunca. */
object Estudio {
    private val dir = File(Sistema.carpeta(), "estudio").apply { mkdirs() }
    private val indice = File(dir, "indice.json"); private val prefs = File(dir, "preferencias.json")
    val fotos = mutableStateListOf<FotoGuardada>(); val minis = mutableStateMapOf<String, ImageBitmap>()
    /** Las carpetas propias, en su orden. Cada foto está en una o en ninguna. */
    val carpetas = mutableStateListOf<String>()
    val formulas = mutableStateListOf<Formula>(); val favoritos = mutableStateListOf<String>(); val usos = mutableStateMapOf<String, Int>()
    /** Apartados abiertos en el panel de edición (ventana ancha), orden y tamaño de la galería. */
    val abiertas = mutableStateListOf("Luz", "Color", "Enderezar", "Medidas", "Flash"); var orden by mutableStateOf("nuevas"); var tam by mutableStateOf(190f)
    var portapapeles by mutableStateOf<Edicion?>(null)
    private var revelado = 1
    /** El orden de la barra de herramientas (móvil) y el de los apartados de Ajustes (ventana ancha). Vacío: el de fábrica. Lo organiza Organizar.kt. */
    val ordenHerr = mutableStateListOf<String>(); val ordenSecc = mutableStateListOf<String>()

    init {
        runCatching {
            // hasta la 0.3 el índice era solo la lista de fotos; ahora lleva también las carpetas
            val t = indice.takeIf { it.exists() }?.readText() ?: "[]"; val j = if (t.trimStart().startsWith("[")) JSONObject().put("fotos", JSONArray(t)) else JSONObject(t)
            j.optJSONArray("carpetas")?.mapa { carpetas.add(it.toString()) }
            j.getJSONArray("fotos").mapa { val f = it as JSONObject; fotos.add(FotoGuardada(f.getString("id"), f.getString("nombre"), Edicion.de(f.getString("edicion")), if (f.has("carpeta")) f.getString("carpeta") else null, f.optLong("fecha"))) }
            fotos.mapNotNull { it.carpeta }.distinct().filter { it !in carpetas }.forEach { carpetas.add(it) }
        }.onFailure { runCatching { indice.copyTo(File(dir, "indice-roto.json"), true) } }
        Motor.carpetaCapas(dir.absolutePath)
        val hay = dir.list()?.toSet() ?: emptySet(); fotos.forEach { it.pintada = "${it.id}.pincel" in hay }
        // fotos de capas que ya no usa ninguna: solo las que llevan un rato así (la de una foto abierta puede no estar guardada todavía)
        if (indice.exists()) { val usa = fotos.flatMap { f -> f.edicion.value.capas.mapNotNull { it.img } }.toSet(); kotlin.concurrent.thread { runCatching { dir.listFiles()?.filter { it.name.startsWith("capa-") && it.name !in usa && System.currentTimeMillis() - it.lastModified() > 86_400_000 }?.forEach { it.delete() } } } }
        runCatching { val j = JSONObject(prefs.readText()); j.getJSONArray("favoritos").mapa { favoritos.add(it.toString()) }; j.getJSONArray("formulas").mapa { val f = it as JSONObject; formulas.add(Formula(f.getString("nombre"), Edicion.de(f.getString("edicion")))) }
            j.getJSONObject("usos").let { u -> u.keys().forEach { k -> usos[k] = u.getInt(k) } }
            j.optJSONArray("abiertas")?.let { a -> abiertas.clear(); a.mapa { if (it != "Luna") abiertas.add(it.toString()) } }; orden = j.optString("orden", orden); tam = j.optDouble("tam", tam.toDouble()).toFloat().coerceIn(130f, 300f); revelado = j.optInt("revelado", 1)
            j.optJSONArray("herramientas")?.mapa { ordenHerr.add(it.toString()) }; j.optJSONArray("apartados")?.mapa { ordenSecc.add(it.toString()) } }
        // desde la 0.6 los ajustes van antes del filtro: las miniaturas de las fotos con las dos cosas se rehacen solas al verlas
        if (revelado < 2) { fotos.filter { f -> f.edicion.value.let { e -> e.v.isNotEmpty() && Datos.filtros.any { it.id == e.filtro } } }.forEach { mini(it.id).delete() }; revelado = 2; guardaPrefs() }
    }
    private fun escribe(f: File, s: String) { val t = File(f.path + ".tmp"); t.writeText(s); if (!t.renameTo(f)) { f.delete(); t.renameTo(f) } }
    @Synchronized fun guarda() = escribe(indice, JSONObject().put("carpetas", JSONArray(carpetas.toList())).put("fotos", JSONArray(fotos.map { f -> JSONObject().put("id", f.id).put("nombre", f.nombre).put("edicion", f.edicion.value.json()).put("fecha", f.fecha).also { j -> f.carpeta?.let { j.put("carpeta", it) } } })).toString())
    @Synchronized fun guardaPrefs() = escribe(prefs, JSONObject().put("favoritos", JSONArray(favoritos.toList())).put("usos", JSONObject(usos.toMap() as Map<*, *>)).put("formulas", JSONArray(formulas.map { JSONObject().put("nombre", it.nombre).put("edicion", it.edicion.json()) }))
        .put("abiertas", JSONArray(abiertas.toList())).put("orden", orden).put("tam", tam.toDouble()).put("revelado", revelado).put("herramientas", JSONArray(ordenHerr.toList())).put("apartados", JSONArray(ordenSecc.toList())).toString())
    fun abre(seccion: String) { if (!abiertas.remove(seccion)) abiertas.add(seccion); guardaPrefs() }

    fun original(f: FotoGuardada) = File(dir, "${f.id}.orig"); private fun mini(id: String) = File(dir, "$id.jpg")
    fun importa(e: Entrada): FotoGuardada { val b = e.lee(); val f = FotoGuardada(UUID.randomUUID().toString(), e.nombre, Edicion(), fecha = Motor.fecha(b).takeIf { it > 0 } ?: e.fecha); original(f).writeBytes(b); return f }
    /** `sitio` = su puesto en la lista: varias fotos de una vez entran en su orden. */
    fun anade(f: FotoGuardada, sitio: Int = 0) { fotos.add(sitio.coerceIn(0, fotos.size), f) }
    fun borra(l: Collection<FotoGuardada>) { fotos.removeAll(l.toSet()); l.forEach { minis.remove(it.id); original(it).delete(); mini(it.id).delete(); pincel(it).delete() }; guarda() }

    // ---------- capas y pincel ----------
    private fun pincel(f: FotoGuardada) = File(dir, "${f.id}.pincel")
    fun mascara(f: FotoGuardada): ByteArray? = if (f.pintada) runCatching { pincel(f).readBytes() }.getOrNull() else null
    fun ponMascara(f: FotoGuardada, b: ByteArray) { if (b.isEmpty()) pincel(f).delete() else pincel(f).writeBytes(b); f.pintada = b.isNotEmpty() }
    /** Guarda una foto para ponerla encima de otra. Devuelve su archivo. */
    fun guardaCapa(b: ByteArray, toma: Boolean): String { val j = Motor.paraCapa(b, if (toma) 4096 else 3072, if (toma) 95 else 92); val n = "capa-${UUID.randomUUID().toString().uppercase()}.jpg"; File(dir, n).writeBytes(j); return n }
    private val minisCapa = java.util.concurrent.ConcurrentHashMap<String, ImageBitmap>()
    fun miniCapa(n: String): ImageBitmap? = minisCapa[n] ?: runCatching { Sistema.imagen(Motor.mini(File(dir, n).readBytes(), 200)) }.getOrNull()?.also { minisCapa[n] = it }

    // ---------- miniaturas ----------
    private val puestas = ArrayDeque<String>()
    private fun pon(id: String, i: ImageBitmap) { minis[id] = i; synchronized(puestas) { puestas.remove(id); puestas.addLast(id); while (puestas.size > 260) minis.remove(puestas.removeFirst()) } }
    fun ponMini(f: FotoGuardada, jpg: ByteArray) { mini(f.id).writeBytes(jpg); Sistema.imagen(jpg)?.let { pon(f.id, it) } }
    private val taller = Dispatchers.IO.limitedParallelism(if (Sistema.escritorio) 3 else 1)
    /** La lee del disco y, si todavía no hay (foto recién importada), la hace. */
    suspend fun leeMini(f: FotoGuardada) {
        if (f.id in minis) return
        if (withContext(Dispatchers.IO) { runCatching { Sistema.imagen(mini(f.id).readBytes())!! }.getOrNull() }?.also { pon(f.id, it) } == null) withContext(taller) { runCatching { haceMini(f) } }
    }
    /** Abre la foto en el motor (hay que cerrarla) y le dice su nombre y su día, que salen en los marcos con texto. */
    fun sesion(f: FotoGuardada, lado: Int): Long {
        val o = original(f).readBytes(); val b = Sistema.prepara(o); val s = Motor.abre(b, lado); val d = (f.fecha.takeIf { it > 0 } ?: fecha(original(f).lastModified())).toString()
        Motor.nombra(s, f.nombre, if (d.length >= 8) "${d.take(4)}.${d.substring(4, 6)}.${d.substring(6, 8)}" else "", if (b === o) null else o); return s
    }
    private fun haceMini(f: FotoGuardada) {
        if (f.limpia) { ponMini(f, Motor.mini(Sistema.prepara(original(f).readBytes()), 720)); return }
        val s = sesion(f, 1024); try { mascara(f)?.let { Motor.ponMascara(s, it) }; val buf = ByteBuffer.allocateDirect(1100 * 1100 * 4 * 2).order(ByteOrder.nativeOrder()); val r = Motor.vista(s, f.edicion.value.paraMotor(), false, 0, buf); if (r > 0) Sistema.imagen(buf, (r shr 32).toInt(), (r and 0xffffffffL).toInt()).let { ponMini(f, Sistema.jpg(it, 720)) } } finally { Motor.cierra(s) }
    }

    /** Pone la edición de otra foto, menos lo que es de cada una (ver `Edicion.para`). */
    fun pega(f: FotoGuardada, e: Edicion) { f.edicion.value = e.para(f.edicion.value); guarda(); haceMini(f) }
    fun nombreSalida(f: FotoGuardada, png: Boolean) = f.nombre.substringBeforeLast('.').ifEmpty { "foto" } + "_editor2." + if (png) "png" else "jpg"
    fun exportada(f: FotoGuardada, png: Boolean, calidad: Int): ByteArray { val s = sesion(f, Sistema.ladoVista); try { mascara(f)?.let { Motor.ponMascara(s, it) }; return Motor.exporta(s, f.edicion.value.paraMotor(), png, calidad) } finally { Motor.cierra(s) } }
    fun exporta(f: FotoGuardada, png: Boolean, calidad: Int) { Sistema.guarda(exportada(f, png, calidad), nombreSalida(f, png)).let { if (it.startsWith("No se pudo")) error(it) } }

    // ---------- carpetas ----------
    private fun igual(a: String, b: String) = a.equals(b, ignoreCase = true)
    /** Devuelve el nombre con el que queda, o nada si está vacío. Si ya existía, es la misma carpeta. */
    fun nuevaCarpeta(n: String): String? { val t = n.trim(); if (t.isEmpty()) return null; carpetas.firstOrNull { igual(it, t) }?.let { return it }; carpetas.add(t); guarda(); return t }
    fun renombra(viejo: String, n: String): String { val t = n.trim(); val k = carpetas.indexOf(viejo); if (k < 0 || t.isEmpty() || t == viejo || carpetas.any { it != viejo && igual(it, t) }) return viejo; carpetas[k] = t; fotos.forEach { if (it.carpeta == viejo) it.carpeta = t }; guarda(); return t }
    /** Las fotos se quedan en el Estudio. */
    fun quitaCarpeta(n: String) { carpetas.remove(n); fotos.forEach { if (it.carpeta == n) it.carpeta = null }; guarda() }
    fun mueve(ids: Collection<String>, n: String?) { val s = ids.toSet(); fotos.forEach { if (it.id in s) it.carpeta = n }; guarda() }

    // ---------- orden ----------
    private val abc = Collator.getInstance(Locale.forLanguageTag("es")); private val cifras = Regex("\\d+")
    /** Para ordenar por nombre: así IMG_9 va antes que IMG_10. */
    private fun clave(f: FotoGuardada) = abc.getCollationKey(cifras.replace(f.nombre) { it.value.padStart(12, '0') })
    fun ordena(l: List<FotoGuardada>, como: String) = when (como) { "fecha" -> l.sortedByDescending { it.fecha }; "nombre" -> l.map { it to clave(it) }.sortedWith { a, b -> a.second.compareTo(b.second) }.map { it.first }; "editadas" -> l.sortedBy { it.limpia }; else -> l }
    private val sello = DateTimeFormatter.ofPattern("yyyyMMddHHmmss")
    fun fecha(milis: Long): Long = if (milis <= 0) 0 else Instant.ofEpochMilli(milis).atZone(ZoneId.systemDefault()).format(sello).toLong()
    /** Las fotos de antes de la 0.4 no tienen la fecha apuntada. */
    suspend fun miraFechas() { val l = fotos.filter { it.fecha == 0L }; if (l.isEmpty()) return; withContext(taller) { l.forEach { f -> f.fecha = runCatching { Motor.fecha(original(f).readBytes()) }.getOrDefault(0L).takeIf { it > 0 } ?: fecha(original(f).lastModified()) } }; guarda() }

    /** `todos` en el orden guardado; lo que no esté en él (algo nuevo de una versión), al final. */
    fun ordenados(todos: List<String>, orden: List<String>) = orden.filter { it in todos }.distinct().let { o -> o + todos.filter { it !in o } }
    val herramientas: List<Herramienta> get() = ordenados(Datos.herramientas.map { it.id }, ordenHerr).map { id -> Datos.herramientas.first { it.id == id } }
    fun pon(l: androidx.compose.runtime.snapshots.SnapshotStateList<String>, n: List<String>) { l.clear(); l.addAll(n); guardaPrefs() }
    fun ponFormulas(n: List<Formula>) { formulas.clear(); formulas.addAll(n); guardaPrefs() }

    fun favorito(id: String) { if (!favoritos.remove(id)) favoritos.add(id); guardaPrefs() }
    fun cuentaUso(id: String?) { if (id != null) { usos[id] = (usos[id] ?: 0) + 1; guardaPrefs() } }
    val masUsados get() = usos.entries.sortedByDescending { it.value }.mapNotNull { Datos.todos[it.key] }.filter { !it.viejo }.take(20)
}

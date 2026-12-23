package com.pillopips.editor2

import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.ui.graphics.ImageBitmap
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.util.UUID

class Entrada(val nombre: String, val bytes: ByteArray)
class FotoGuardada(val id: String, val nombre: String, edicion: Edicion) { var edicion = mutableStateOf(edicion) }
class Formula(val nombre: String, val edicion: Edicion)

/** Las fotos importadas, con su edición y su miniatura, en la carpeta de la app. El original no se toca nunca. */
object Estudio {
    private val dir = File(Sistema.carpeta(), "estudio").apply { mkdirs() }
    private val indice = File(dir, "indice.json"); private val prefs = File(dir, "preferencias.json")
    val fotos = mutableStateListOf<FotoGuardada>(); val minis = mutableStateMapOf<String, ImageBitmap>()
    val formulas = mutableStateListOf<Formula>(); val favoritos = mutableStateListOf<String>(); val usos = mutableStateMapOf<String, Int>()

    init {
        runCatching { JSONArray(indice.readText()).mapa { val j = it as JSONObject; fotos.add(FotoGuardada(j.getString("id"), j.getString("nombre"), Edicion.de(j.getString("edicion")))) } }
        runCatching { val j = JSONObject(prefs.readText()); j.getJSONArray("favoritos").mapa { favoritos.add(it.toString()) }; j.getJSONArray("formulas").mapa { val f = it as JSONObject; formulas.add(Formula(f.getString("nombre"), Edicion.de(f.getString("edicion")))) }
            j.getJSONObject("usos").let { u -> u.keys().forEach { k -> usos[k] = u.getInt(k) } } }
    }
    private fun escribe(f: File, s: String) { val t = File(f.path + ".tmp"); t.writeText(s); if (!t.renameTo(f)) { f.delete(); t.renameTo(f) } }
    @Synchronized fun guarda() = escribe(indice, JSONArray(fotos.map { JSONObject().put("id", it.id).put("nombre", it.nombre).put("edicion", it.edicion.value.json()) }).toString())
    @Synchronized fun guardaPrefs() = escribe(prefs, JSONObject().put("favoritos", JSONArray(favoritos.toList())).put("usos", JSONObject(usos.toMap() as Map<*, *>)).put("formulas", JSONArray(formulas.map { JSONObject().put("nombre", it.nombre).put("edicion", it.edicion.json()) })).toString())

    fun original(f: FotoGuardada) = File(dir, "${f.id}.orig"); private fun mini(id: String) = File(dir, "$id.jpg")
    fun importa(e: Entrada): FotoGuardada { val f = FotoGuardada(UUID.randomUUID().toString(), e.nombre, Edicion()); original(f).writeBytes(e.bytes); return f }
    fun anade(f: FotoGuardada) { fotos.add(0, f); guarda() }
    fun borra(f: FotoGuardada) { fotos.remove(f); minis.remove(f.id); original(f).delete(); mini(f.id).delete(); guarda() }
    fun ponMini(f: FotoGuardada, jpg: ByteArray) { mini(f.id).writeBytes(jpg); Sistema.imagen(jpg)?.let { minis[f.id] = it } }
    fun leeMini(id: String) { if (id !in minis) runCatching { Sistema.imagen(mini(id).readBytes())?.let { minis[id] = it } } }
    fun favorito(id: String) { if (!favoritos.remove(id)) favoritos.add(id); guardaPrefs() }
    fun cuentaUso(id: String?) { if (id != null) { usos[id] = (usos[id] ?: 0) + 1; guardaPrefs() } }
    val masUsados get() = usos.entries.sortedByDescending { it.value }.mapNotNull { Datos.todos[it.key] }.filter { !it.viejo }.take(20)
}

package com.pillopips.editor2

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.graphics.ImageBitmap
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.concurrent.locks.ReentrantLock
import kotlin.concurrent.thread
import kotlin.concurrent.withLock

/** La foto abierta en el editor. Un solo hilo habla con el motor: primero la vista previa y, cuando está libre, las miniaturas. */
class Modelo(val foto: FotoGuardada) {
    var edicion by mutableStateOf(foto.edicion.value); private set
    var vista by mutableStateOf<ImageBitmap?>(null); private set
    var original by mutableStateOf<ImageBitmap?>(null); private set
    var comparando by mutableStateOf(false)
    var ocupado by mutableStateOf(true); private set
    var aviso by mutableStateOf(""); var error by mutableStateOf<String?>(null); private set
    var recortando by mutableStateOf(false)
    val minis = mutableStateMapOf<String, ImageBitmap>()
    var ancho = 0; private set; var alto = 0; private set
    var milis by mutableStateOf(0L); private set
    private val alEntrar = foto.edicion.value
    private val historia = mutableStateListOf(alEntrar); var paso by mutableStateOf(0); private set
    val puedeDeshacer get() = paso > 0; val puedeRehacer get() = paso < historia.size - 1; val hayCambios get() = edicion != alEntrar

    private val cerrojo = ReentrantLock(); private val hay = cerrojo.newCondition(); private var pide: Pair<Edicion, Boolean>? = null; private val colaMinis = ArrayDeque<String>(); private val tareas = ArrayDeque<(Long) -> Unit>(); private var fin = false; private var sujetoVisto = false
    private var buf = ByteBuffer.allocateDirect(16 shl 20).order(ByteOrder.nativeOrder())

    init {
        thread(name = "motor") {
            var s = 0L
            try {
                s = Motor.abre(Sistema.prepara(Estudio.original(foto).readBytes()), Sistema.ladoVista); val m = Motor.medidas(s); ancho = m[0].toInt(); alto = m[1].toInt()
                original = pinta { Motor.vista(s, Edicion().json(), true, it) }; ocupado = false; aviso = "$ancho × $alto"; pide()
                while (true) {
                    var p: Pair<Edicion, Boolean>? = null; var t: ((Long) -> Unit)? = null; var mi: String? = null
                    cerrojo.withLock { while (!fin && pide == null && tareas.isEmpty() && colaMinis.isEmpty()) hay.await(); if (fin && tareas.isEmpty()) return@thread; p = pide; pide = null; if (p == null) t = tareas.removeFirstOrNull(); if (p == null && t == null) mi = colaMinis.removeFirstOrNull() }
                    p?.let { (e, todo) ->
                        // la primera vez que un look necesita saber dónde está la persona, hay que buscarla (una vez por foto)
                        val busca = e.usaSujeto && !todo && !sujetoVisto; if (busca) { sujetoVisto = true; ocupado = true; aviso = "Buscando a la persona…" }
                        val t0 = System.nanoTime(); vista = pinta { b -> Motor.vista(s, e.json(), todo, b) }; milis = (System.nanoTime() - t0) / 1_000_000; if (busca) ocupado = false
                    }
                    t?.invoke(s); mi?.let { id -> runCatching { pinta { b -> Motor.miniatura(s, id.ifEmpty { null }, b) }?.let { minis[id] = it } } }
                }
            } catch (e: Throwable) { error = e.message ?: e.toString(); ocupado = false } finally { if (s != 0L) Motor.cierra(s) }
        }
    }
    private fun pinta(f: (ByteBuffer) -> Long): ImageBitmap? {
        var r = f(buf); if (r < 0) { buf = ByteBuffer.allocateDirect((-r).toInt()).order(ByteOrder.nativeOrder()); r = f(buf) }
        val w = (r shr 32).toInt(); val h = (r and 0xffffffffL).toInt(); return if (w > 0 && h > 0) Sistema.imagen(buf, w, h) else null
    }
    private fun pide() = cerrojo.withLock { pide = (if (recortando) edicion.copy(v = edicion.v + ("frStyle" to 0f)) else edicion) to recortando; hay.signalAll() }
    fun mini(id: String) { if (id !in minis) cerrojo.withLock { colaMinis.remove(id); colaMinis.addFirst(id); while (colaMinis.size > 24) colaMinis.removeLast(); hay.signalAll() } }
    /** Un trabajo largo con la sesión del motor (exportar, medir). */
    fun tarea(f: (Long) -> Unit) = cerrojo.withLock { tareas.addLast(f); hay.signalAll() }

    fun cambia(e: Edicion) { if (e != edicion) { edicion = e; pide() } }
    fun fija() { if (historia[paso] == edicion) return; while (historia.size > paso + 1) historia.removeAt(historia.size - 1); historia.add(edicion); if (historia.size > 80) historia.removeAt(0); paso = historia.size - 1 }
    fun pon(e: Edicion) { cambia(e); fija() }
    fun deshace() { if (puedeDeshacer) { paso--; edicion = historia[paso]; pide() } }
    fun rehace() { if (puedeRehacer) { paso++; edicion = historia[paso]; pide() } }
    fun marca() = paso
    /** Vuelve a como estaba al abrir una herramienta. */
    fun vuelve(m: Int) { while (historia.size > m + 1) historia.removeAt(historia.size - 1); paso = m; edicion = historia[m]; pide() }
    fun recorta(si: Boolean) { recortando = si; vista = null; pide() }

    fun exporta(png: Boolean, calidad: Int, listo: (ByteArray, String) -> Unit) {
        val e = edicion; ocupado = true; aviso = "Preparando la foto…"
        tarea { s -> try { val b = Motor.exporta(s, e.json(), png, calidad); listo(b, foto.nombre.substringBeforeLast('.').ifEmpty { "foto" } + "_editor2." + if (png) "png" else "jpg") } catch (x: Throwable) { aviso = "No se pudo guardar: ${x.message}" }; ocupado = false }
    }
    fun cierra(guardar: Boolean) {
        val e = if (guardar) edicion else alEntrar; foto.edicion.value = e; Estudio.guarda()
        if (guardar && e.filtro != alEntrar.filtro) Estudio.cuentaUso(e.filtro)
        if (error == null) tarea { s -> runCatching { pinta { b -> Motor.vista(s, e.json(), false, b) }?.let { Estudio.ponMini(foto, Sistema.jpg(it, 720)) } } }
        cerrojo.withLock { pide = null; colaMinis.clear(); fin = true; hay.signalAll() }
    }
}

package com.pillopips.editor2

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.graphics.ImageBitmap
import kotlinx.coroutines.CompletableDeferred
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.concurrent.locks.ReentrantLock
import kotlin.concurrent.thread
import kotlin.concurrent.withLock

/** Una vista previa por hacer. `todo` = sin recortar; `mueve` = se está moviendo un control: puede ir a la mitad de tamaño. */
private class Pedido(val e: Edicion, val todo: Boolean, val mueve: Boolean)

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
    private val alEntrar = foto.edicion.value
    private val historia = mutableStateListOf(alEntrar); var paso by mutableStateOf(0); private set
    val puedeDeshacer get() = paso > 0; val puedeRehacer get() = paso < historia.size - 1; val hayCambios get() = edicion != alEntrar

    private val cerrojo = ReentrantLock(); private val hay = cerrojo.newCondition(); private var pide: Pedido? = null; private val colaMinis = ArrayDeque<String>(); private val tareas = ArrayDeque<(Long) -> Unit>(); private var fin = false; private var prisa = false; private var sujetoVisto = false
    private var buf = ByteBuffer.allocateDirect(16 shl 20).order(ByteOrder.nativeOrder())

    private val hilo = thread(name = "motor") {
        var s = 0L
        try {
            s = Motor.abre(Sistema.prepara(Estudio.original(foto).readBytes()), Sistema.ladoVista); val m = Motor.medidas(s); ancho = m[0].toInt(); alto = m[1].toInt()
            original = pinta { Motor.vista(s, Edicion().json(), true, false, it) }; ocupado = false; aviso = "$ancho × $alto"; pide()
            var fina: Pedido? = null; var lento = 0L; var queda = true      // fina = lo último se ha enseñado a la mitad y falta a su tamaño
            while (true) {
                var p: Pedido? = null; var t: ((Long) -> Unit)? = null; var mi: String? = null; var afina = false; var busca = false
                cerrojo.withLock {
                    while (!fin && pide == null && tareas.isEmpty() && colaMinis.isEmpty() && fina == null && !queda) hay.await()
                    // con el control quieto un momento (o al soltarlo) se rehace a su tamaño
                    if (fina != null) { var ns = 170_000_000L; while (!fin && !prisa && pide == null && tareas.isEmpty() && ns > 0) ns = hay.awaitNanos(ns) }
                    if (fin && tareas.isEmpty()) return@thread
                    prisa = false; p = pide; pide = null
                    if (p == null && fina != null && !fin) { p = fina; afina = true }
                    if (p == null) t = tareas.removeFirstOrNull(); if (p == null && t == null) mi = colaMinis.removeFirstOrNull(); busca = p == null && t == null && mi == null
                }
                p?.let { q ->
                    // la primera vez que un look necesita saber dónde está la persona, hay que buscarla (una vez por foto)
                    val espera = q.e.usaSujeto && !q.todo && queda && !sujetoVisto; if (espera) { sujetoVisto = true; ocupado = true; aviso = "Buscando a la persona…" }
                    val rapida = q.mueve && !afina && !espera && lento > 45; val t0 = System.nanoTime(); vista = pinta { b -> Motor.vista(s, q.e.json(), q.todo, rapida, b) }; val ms = (System.nanoTime() - t0) / 1_000_000
                    if (!rapida && !espera) lento = ms; fina = if (rapida) q else null; if (espera) ocupado = false
                }
                t?.invoke(s); mi?.let { id -> runCatching { pinta { b -> Motor.miniatura(s, id.ifEmpty { null }, b) }?.let { minis[id] = it } } }
                if (busca) queda = Motor.adelanta(s)
            }
        } catch (e: Throwable) { error = e.message ?: e.toString(); ocupado = false } finally { if (s != 0L) Motor.cierra(s) }
    }
    fun espera() = hilo.join(5000)

    // ---------- la luna (la herramienta: ControlLuna.kt) ----------
    var lunaAbierta by mutableStateOf(false); private set
    var veLuna by mutableStateOf(VeLuna.BUSCA); private set
    var marcaLuna by mutableStateOf<MarcaLuna?>(null); private set
    /** Cambia cuando hay que volver a buscarla aunque la edición siga señalando el mismo sitio. */
    var otraLuna by mutableStateOf(0); private set
    private var lunaMirada = false; private var lunaDe: Pair<Float, Float>? = null; private var lunaPrimera = true
    private suspend fun <T> pregunta(f: (Long) -> T): T? { val r = CompletableDeferred<T?>(); tarea { s -> r.complete(runCatching { f(s) }.getOrNull()) }; return r.await() }
    fun abreLuna() { lunaAbierta = true; veLuna = VeLuna.BUSCA; lunaMirada = false; lunaPrimera = true; if (edicion.conMarco) pide() }
    fun cierraLuna() { lunaAbierta = false; marcaLuna = null; if (edicion.conMarco) pide() }
    /** Busca la luna de esta edición y enseña cuál es. */
    suspend fun buscaLuna(empieza: Boolean) {
        if (!lunaAbierta || lunaMirada && lunaDe == edicion.lunaEn) return
        val e = edicion; veLuna = VeLuna.BUSCA; val l = pregunta { Motor.luna(it, e.json()) }; if (!lunaAbierta || edicion.lunaEn != e.lunaEn) return
        lunaMirada = true; lunaDe = e.lunaEn; val si = l != null && l.size >= 3; veLuna = if (si) VeLuna.SI else VeLuna.NO
        if (si) { if (empieza && lunaPrimera && edicion.luna == null && edicion.valorLuna < LUNA) cambia(edicion.copy(luna = LUNA)); marcaLuna = MarcaLuna(l!![0], l[1], l[2]) }; lunaPrimera = false
    }
    /** Un toque en la foto (de 0 a 1): esa es la luna. Si ahí no hay ninguna, se queda la que había y lo dice. */
    suspend fun tocaLuna(x: Float, y: Float) {
        if (!lunaAbierta || veLuna == VeLuna.BUSCA || x <= 0f || x >= 1f || y <= 0f || y >= 1f) return
        val antes = veLuna; veLuna = VeLuna.BUSCA; val l = pregunta { Motor.tocaLuna(it, x, y) }; if (!lunaAbierta) return
        if (l == null || l.size < 3) { veLuna = if (antes == VeLuna.NO || antes == VeLuna.NI_AHI) VeLuna.NI_AHI else VeLuna.AHI_NO; return }
        val en = if (l.size > 4) l[3] to l[4] else null; lunaMirada = true; lunaDe = en; veLuna = VeLuna.SI
        val e = edicion.copy(lunaEn = en); pon(if (e.valorLuna == 0f) e.copy(luna = LUNA) else e); marcaLuna = MarcaLuna(l[0], l[1], l[2])
    }
    /** El control vuelve a donde empieza y la luna, a la que encuentra la app. */
    fun restableceLuna() { lunaMirada = false; lunaPrimera = false; otraLuna++; pon(edicion.copy(luna = null, lunaEn = null)) }

    private fun pinta(f: (ByteBuffer) -> Long): ImageBitmap? {
        var r = f(buf); if (r < 0) { buf = ByteBuffer.allocateDirect((-r).toInt()).order(ByteOrder.nativeOrder()); r = f(buf) }
        val w = (r shr 32).toInt(); val h = (r and 0xffffffffL).toInt(); return if (w > 0 && h > 0) Sistema.imagen(buf, w, h) else null
    }
    private fun pide(mueve: Boolean = false) = cerrojo.withLock { pide = Pedido(if (recortando || lunaAbierta) edicion.copy(v = edicion.v + ("frStyle" to 0f)) else edicion, recortando, mueve); hay.signalAll() }
    fun mini(id: String) { if (id !in minis) cerrojo.withLock { colaMinis.remove(id); colaMinis.addFirst(id); while (colaMinis.size > if (Sistema.escritorio) 90 else 24) colaMinis.removeLast(); hay.signalAll() } }
    /** Un trabajo largo con la sesión del motor (exportar, medir). */
    fun tarea(f: (Long) -> Unit) = cerrojo.withLock { tareas.addLast(f); hay.signalAll() }

    /** Mientras se mueve un control. Al soltarlo, `fija`. */
    fun cambia(e: Edicion) { if (e != edicion) { edicion = e; pide(true) } }
    fun fija() { cerrojo.withLock { prisa = true; hay.signalAll() }; if (historia[paso] == edicion) return; while (historia.size > paso + 1) historia.removeAt(historia.size - 1); historia.add(edicion); if (historia.size > 80) historia.removeAt(0); paso = historia.size - 1 }
    fun pon(e: Edicion) { if (e != edicion) { edicion = e; pide() }; fija() }
    fun deshace() { if (puedeDeshacer) { paso--; edicion = historia[paso]; pide() } }
    fun rehace() { if (puedeRehacer) { paso++; edicion = historia[paso]; pide() } }
    fun marca() = paso
    /** Vuelve a como estaba al abrir una herramienta. */
    fun vuelve(m: Int) { while (historia.size > m + 1) historia.removeAt(historia.size - 1); paso = m; edicion = historia[m]; pide() }
    fun recorta(si: Boolean) { recortando = si; vista = null; pide() }

    fun exporta(png: Boolean, calidad: Int, listo: (ByteArray, String) -> Unit) {
        val e = edicion; ocupado = true; aviso = "Preparando la foto…"
        tarea { s -> try { val b = Motor.exporta(s, e.json(), png, calidad); listo(b, Estudio.nombreSalida(foto, png)) } catch (x: Throwable) { aviso = "No se pudo guardar: ${x.message}" }; ocupado = false }
    }
    fun cierra(guardar: Boolean) {
        val e = if (guardar) edicion else alEntrar; foto.edicion.value = e; Estudio.guarda()
        if (guardar && e.filtro != alEntrar.filtro) Estudio.cuentaUso(e.filtro)
        if (error == null) tarea { s -> runCatching { pinta { b -> Motor.vista(s, e.json(), false, false, b) }?.let { Estudio.ponMini(foto, Sistema.jpg(it, 720)) } } }
        cerrojo.withLock { pide = null; colaMinis.clear(); fin = true; hay.signalAll() }
    }
}

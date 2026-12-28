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

/** Lo que hace el pincel, en orden: empezar un trazo, seguirlo, acabarlo (`v` = su versión; negativa, se descarta) o quitar todo lo pintado. */
private class Toque(val x: Float, val y: Float, val empieza: Edicion? = null, val tam: Float = 0f, val oscurece: Boolean = true, val v: Int = 0, val acaba: Boolean = false, val borra: Boolean = false)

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
    private val trazo = ArrayDeque<Toque>()
    private var buf = ByteBuffer.allocateDirect(16 shl 20).order(ByteOrder.nativeOrder())

    private val hilo = thread(name = "motor") {
        var s = 0L
        try {
            s = Estudio.sesion(foto, Sistema.ladoVista); val m = Motor.medidas(s); ancho = m[0].toInt(); alto = m[1].toInt()
            original = pinta { Motor.vista(s, Edicion().paraMotor(), true, 0, it) }; Estudio.mascara(foto)?.let { Motor.ponMascara(s, it) }; ocupado = false; aviso = when (m[4].toInt()) { 1 -> "RAW · $ancho × $alto"; 2 -> "Este RAW no se puede leer: es el JPG de la cámara"; else -> "$ancho × $alto" }; pide()
            var fina: Pedido? = null; var lento = 0L; var medio = 0L; var medida: String? = null; var queda = true      // fina = lo último se ha enseñado a la mitad y falta a su tamaño
            while (true) {
                var p: Pedido? = null; var t: ((Long) -> Unit)? = null; var mi: String? = null; var afina = false; var busca = false
                cerrojo.withLock {
                    while (!fin && pide == null && tareas.isEmpty() && colaMinis.isEmpty() && trazo.isEmpty() && fina == null && !queda) hay.await()
                    // con el control quieto un momento (o al soltarlo) se rehace a su tamaño
                    if (fina != null) { var ns = 170_000_000L; while (!fin && !prisa && pide == null && tareas.isEmpty() && ns > 0) ns = hay.awaitNanos(ns) }
                    if (fin && tareas.isEmpty()) return@thread
                    prisa = false; p = pide; pide = null
                    if (p == null && fina != null && !fin) { p = fina; afina = true }
                    if (p == null) t = tareas.removeFirstOrNull(); if (p == null && t == null) mi = colaMinis.removeFirstOrNull(); busca = p == null && t == null && mi == null
                }
                pinta(s)
                p?.let { q ->
                    // la primera vez que un look necesita saber dónde está la persona, hay que buscarla (una vez por foto)
                    val espera = q.e.usaSujeto && !q.todo && queda && !sujetoVisto; if (espera) { sujetoVisto = true; ocupado = true; aviso = "Buscando a la persona…" }
                    // si el aparato va lento, a la mitad mientras se mueve; y si ni así llega, a la tercera parte
                    val rapida = if (!q.mueve || afina || espera || lento <= 45) 0 else if (medio <= 60) 1 else 2; val t0 = System.nanoTime(); vista = pinta { b -> Motor.vista(s, q.e.paraMotor(), q.todo, rapida, b) }; val ms = (System.nanoTime() - t0) / 1_000_000
                    if (rapida == 0 && !espera) lento = ms; if (rapida == 1) medio = if (q.e.filtro == medida) (medio + ms) / 2 else ms; if (rapida == 0 && q.e.filtro != medida) medio = 0; medida = q.e.filtro; fina = if (rapida > 0) q else null; if (espera) ocupado = false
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
        if (!lunaAbierta || lunaMirada && lunaDe == edicion.lunaEn || conTomas) return
        val e = edicion; veLuna = VeLuna.BUSCA; val l = pregunta { Motor.luna(it, e.paraMotor()) }; if (!lunaAbierta || edicion.lunaEn != e.lunaEn) return
        lunaMirada = true; lunaDe = e.lunaEn; val si = l != null && l.size >= 3; veLuna = if (si) VeLuna.SI else VeLuna.NO
        if (si) { if (empieza && lunaPrimera && edicion.luna == null && edicion.valorLuna < LUNA) cambia(edicion.copy(luna = LUNA)); lunaVista = l!!; marcaLuna = MarcaLuna(l[0], l[1], l[2]) }; lunaPrimera = false
    }
    /** Al mover «Tamaño», enseña hasta dónde llega. */
    fun veZona(tam: Float) { val l = lunaVista; if (l.size < 16) return; val t = (tam + 6).coerceIn(0f, 12f); val i = minOf(11, t.toInt()); marcaLuna = MarcaLuna(l[0], l[1], l[2], l[3 + i] + (l[4 + i] - l[3 + i]) * (t - i)) }
    private var lunaVista = FloatArray(0)
    /** Un toque en la foto (de 0 a 1): esa es la luna. Si ahí no hay ninguna, se queda la que había y lo dice. */
    suspend fun tocaLuna(x: Float, y: Float) {
        if (!lunaAbierta || conTomas || veLuna == VeLuna.BUSCA || x <= 0f || x >= 1f || y <= 0f || y >= 1f) return
        val antes = veLuna; veLuna = VeLuna.BUSCA; val l = pregunta { Motor.tocaLuna(it, x, y) }; if (!lunaAbierta) return
        if (l == null || l.size < 3) { veLuna = if (antes == VeLuna.NO || antes == VeLuna.NI_AHI) VeLuna.NI_AHI else VeLuna.AHI_NO; return }
        lunaVista = l; val en = if (l.size > 17) l[16] to l[17] else null; lunaMirada = true; lunaDe = en; veLuna = VeLuna.SI
        val e = edicion.copy(lunaEn = en); pon(if (e.valorLuna == 0f) e.copy(luna = LUNA) else e); marcaLuna = MarcaLuna(l[0], l[1], l[2])
    }
    /** Los controles vuelven a donde empiezan y la luna, a la que encuentra la app. */
    fun restableceLuna() { lunaMirada = false; lunaPrimera = false; otraLuna++; pon(edicion.sinLuna()) }

    /** Con una doble exposición la luna no se ajusta. */
    val conTomas get() = edicion.tomas.any { it.ve }

    // ---------- capas y pincel (Capas.kt) ----------
    /** La capa de foto o la toma que se mueve al arrastrar sobre la foto. */
    var capaAbierta by mutableStateOf<String?>(null)
    var pintando by mutableStateOf(false); private set
    var pincelTam by mutableStateOf(0.55f); var pincelOscurece by mutableStateOf(true)
    private var versiones = 0; private val conTrazos = mutableStateMapOf(0 to foto.pintada); val hayTrazos get() = conTrazos[edicion.mascara] == true
    fun abrePincel() { pintando = true; if (edicion.conMarco) pide() }
    fun cierraPincel() { pintando = false; if (edicion.conMarco) pide() }
    private fun toca(t: Toque) = cerrojo.withLock { trazo.addLast(t); hay.signalAll() }
    /** Un trazo: puntos de la vista, de 0 a 1. */
    fun trazoEmpieza(x: Float, y: Float) { toca(Toque(x, y, edicion, pincelTam, pincelOscurece)); pide(true) }
    fun trazoSigue(x: Float, y: Float) { toca(Toque(x, y)); pide(true) }
    fun trazoAcaba() { val v = ++versiones; conTrazos[v] = true; toca(Toque(0f, 0f, v = v, acaba = true)); pon(edicion.copy(mascara = v)) }
    fun trazoCancela() { toca(Toque(0f, 0f, v = -1, acaba = true)); pide() }
    fun borraTrazos() { if (hayTrazos) pon(edicion.copy(mascara = otraVacia())) }
    private fun otraVacia(): Int { val v = ++versiones; conTrazos[v] = false; toca(Toque(0f, 0f, v = v, borra = true)); return v }
    /** En el hilo del motor: pinta lo que haya llegado desde la última vista. */
    private fun pinta(s: Long) {
        val l = cerrojo.withLock { trazo.toList().also { trazo.clear() } }; if (l.isEmpty()) return; val xy = ArrayList<Float>(); var de: Toque? = null
        fun suelta() { val d = de ?: trazoDe ?: return; if (xy.isNotEmpty()) Motor.pinta(s, d.empieza!!.paraMotor(), xy.toFloatArray(), de != null, d.tam, d.oscurece); xy.clear(); trazoDe = d; de = null }
        runCatching { l.forEach { t -> when { t.borra -> { suelta(); Motor.borraTrazos(s, t.v) }; t.acaba -> { suelta(); Motor.acabaTrazo(s, t.v); trazoDe = null }; else -> { if (t.empieza != null) { suelta(); de = t }; xy.add(t.x); xy.add(t.y) } } }; suelta() }
    }
    private var trazoDe: Toque? = null
    /** Prepara y guarda una foto para ponerla encima. Devuelve su archivo, o nada si no se puede abrir. */
    suspend fun guardaFoto(e: Entrada, toma: Boolean): String? {
        ocupado = true; try { return kotlinx.coroutines.withContext(kotlinx.coroutines.Dispatchers.IO) { runCatching { Estudio.guardaCapa(Sistema.prepara(e.lee()), toma) }.getOrNull() }.also { if (it == null) aviso = "No se pudo usar esa foto" } } finally { ocupado = false }
    }
    /** ¿Se puede restablecer algo? */
    val tocada get() = hayTrazos || edicion.copy(mascara = 0) != Edicion()
    fun restablece() = pon(Edicion(mascara = if (hayTrazos) otraVacia() else edicion.mascara))

    private fun pinta(f: (ByteBuffer) -> Long): ImageBitmap? {
        var r = f(buf); if (r < 0) { buf = ByteBuffer.allocateDirect((-r).toInt()).order(ByteOrder.nativeOrder()); r = f(buf) }
        val w = (r shr 32).toInt(); val h = (r and 0xffffffffL).toInt(); return if (w > 0 && h > 0) Sistema.imagen(buf, w, h) else null
    }
    private fun pide(mueve: Boolean = false) = cerrojo.withLock { pide = Pedido(if (recortando || lunaAbierta || pintando) edicion.copy(v = edicion.v + ("frStyle" to 0f)) else edicion, recortando, mueve); hay.signalAll() }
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
    /** Los pasos, del primero (como estaba al abrirla) al último, y volver a uno (Historial.kt). */
    val pasos: List<Edicion> get() = historia
    fun va(i: Int) { if (i in historia.indices && i != paso) { paso = i; edicion = historia[i]; pide() } }
    /** Vuelve a como estaba al abrir una herramienta. */
    fun vuelve(m: Int) { while (historia.size > m + 1) historia.removeAt(historia.size - 1); paso = m; edicion = historia[m]; pide() }
    fun recorta(si: Boolean) { recortando = si; vista = null; pide() }

    fun exporta(png: Boolean, calidad: Int, listo: (ByteArray, String) -> Unit) {
        val e = edicion; ocupado = true; aviso = "Preparando la foto…"
        tarea { s -> try { val b = Motor.exporta(s, e.paraMotor(), png, calidad); listo(b, Estudio.nombreSalida(foto, png)) } catch (x: Throwable) { aviso = "No se pudo guardar: ${x.message}" }; ocupado = false }
    }
    fun cierra(guardar: Boolean) {
        val e = if (guardar) edicion.sinVacias() else alEntrar; foto.edicion.value = e.copy(mascara = 0); Estudio.guarda()
        if (guardar && e.filtro != alEntrar.filtro) Estudio.cuentaUso(e.filtro)
        if (error == null) tarea { s -> if (guardar && versiones > 0) runCatching { Estudio.ponMascara(foto, Motor.mascara(s, e.mascara)) }; runCatching { pinta { b -> Motor.vista(s, e.paraMotor(), false, 0, b) }?.let { Estudio.ponMini(foto, Sistema.jpg(it, 720)) } } }
        cerrojo.withLock { pide = null; colaMinis.clear(); fin = true; hay.signalAll() }
    }
}

package com.pillopips.editor2

import org.json.JSONArray
import org.json.JSONObject
import kotlin.math.abs

data class Geo(val angulo: Float = 0f, val cuarto: Int = 0, val espejo: Boolean = false, val aspecto: String = "orig", val w: Float = 0f, val h: Float = 0f, val ox: Float = 0f, val oy: Float = 0f) {
    val recta get() = angulo == 0f && cuarto % 4 == 0 && !espejo && w == 0f && (aspecto == "orig" || aspecto == "free")
    private val m: FloatArray get() { val a = Math.toRadians((angulo + 90 * cuarto).toDouble()); val c = Math.cos(a).toFloat(); val s = Math.sin(a).toFloat(); val f = if (espejo) -1f else 1f; return floatArrayOf(c * f, s, -s * f, c) }
    fun marco(fw: Float, fh: Float) = if (cuarto % 2 != 0) fh to fw else fw to fh
    /** ¿Cabe en la foto girada un recorte de este tamaño y centro? */
    fun cabe(fw: Float, fh: Float, r: Corte): Boolean { val m = m; return abs(m[0] * r.ox + m[1] * r.oy) + (abs(m[0]) * r.w + abs(m[1]) * r.h) / 2 <= fw / 2 + 0.5f && abs(m[2] * r.ox + m[3] * r.oy) + (abs(m[2]) * r.w + abs(m[3]) * r.h) / 2 <= fh / 2 + 0.5f }
    fun proporcion(fw: Float, fh: Float): Float? = when (aspecto) { "free" -> null; "orig" -> marco(fw, fh).let { it.first / it.second }; else -> aspecto.split(':').mapNotNull { it.toFloatOrNull() }.let { if (it.size == 2 && it[1] > 0) it[0] / it[1] else null } }
    fun corte(fw: Float, fh: Float): Corte {
        val f = marco(fw, fh); if (w > 0 && h > 0) return Corte(w, h, ox, oy); if (angulo == 0f && aspecto == "orig") return Corte(f.first, f.second, 0f, 0f)
        val ar = proporcion(fw, fh) ?: (f.first / f.second); val m = m; val t = maxOf(1f, minOf(fw / 2 / maxOf(1e-4f, abs(m[0]) * ar + abs(m[1])), fh / 2 / maxOf(1e-4f, abs(m[2]) * ar + abs(m[3])))); return Corte(2 * ar * t, 2 * t, 0f, 0f)
    }
    /** De la foto a lo que se ve (recortado y girado) y al revés; las dos cosas de 0 a 1, y hacia abajo. */
    fun aVista(fw: Float, fh: Float, x: Float, y: Float): Pair<Float, Float> { val m = m; val c = corte(fw, fh); val sx = (x - 0.5f) * fw; val sy = (y - 0.5f) * fh; return 0.5f + (m[0] * sx + m[2] * sy - c.ox) / c.w to 0.5f + (m[1] * sx + m[3] * sy - c.oy) / c.h }
    fun aFoto(fw: Float, fh: Float, x: Float, y: Float): Pair<Float, Float> { val m = m; val c = corte(fw, fh); val dx = (x - 0.5f) * c.w + c.ox; val dy = (y - 0.5f) * c.h + c.oy; return 0.5f + (m[0] * dx + m[1] * dy) / fw to 0.5f + (m[2] * dx + m[3] * dy) / fh }
    fun con(c: Corte) = copy(w = c.w, h = c.h, ox = c.ox, oy = c.oy)
    /** Lo más lejos que se puede ir de `a` (que cabe) hacia `b` sin salirse de la foto. */
    private fun hacia(fw: Float, fh: Float, a: Corte, b: Corte): Corte { if (cabe(fw, fh, b)) return b; var lo = 0f; var hi = 1f; repeat(14) { val k = (lo + hi) / 2; if (cabe(fw, fh, a.mezcla(b, k))) lo = k else hi = k }; return a.mezcla(b, lo) }
    /** Mover el recorte: primero de lado y luego en vertical, así al tocar un borde sigue resbalando por él. */
    fun mueve(fw: Float, fh: Float, a: Corte, tx: Float, ty: Float): Corte { var c = a; repeat(3) { c = hacia(fw, fh, c, c.copy(ox = a.ox + tx)); c = hacia(fw, fh, c, c.copy(oy = a.oy + ty)) }; return c }
    /** Tirar de una esquina (sx, sy = −1 o 1) con la contraria quieta. */
    fun estira(fw: Float, fh: Float, a: Corte, sx: Int, sy: Int, tx: Float, ty: Float): Corte {
        val fx = a.ox - sx * a.w / 2; val fy = a.oy - sy * a.h / 2
        fun de(w: Float, h: Float) = Corte(w, h, fx + sx * w / 2, fy + sy * h / 2)
        var w = maxOf(64f, a.w + sx * tx); var h = maxOf(64f, a.h + sy * ty); val ar = proporcion(fw, fh)
        if (ar != null) { if (w / h > ar) w = h * ar else h = w / ar; return hacia(fw, fh, a, de(w, h)) }
        var c = a; repeat(3) { c = hacia(fw, fh, c, de(w, c.h)); c = hacia(fw, fh, c, de(c.w, h)) }; return c
    }
}
/** Recorte en píxeles de la foto: tamaño y centro. */
data class Corte(val w: Float, val h: Float, val ox: Float, val oy: Float) { fun mezcla(b: Corte, k: Float) = Corte(w + (b.w - w) * k, h + (b.h - h) * k, ox + (b.ox - ox) * k, oy + (b.oy - oy) * k) }
typealias Puntos = List<Pair<Float, Float>>
val RECTA: Puntos = listOf(0f to 0f, 1f to 1f)

/** La edición de una foto. Se guarda con el mismo JSON que la app de iPhone. */
data class Edicion(
    val v: Map<String, Float> = emptyMap(), val filtro: String? = null, val fuerza: Float = 1f, val caracter: Float = 0f, val calidez: Float = 0f, val fxBlur: Float = 1f, val fxPal: Int = 0, val fxGrain: Float = 1f,
    val fxSharp: Float = 0f, val fxSil: Float = 0f, val fGrain: Float = 1f, val curvas: List<Puntos> = List(4) { RECTA }, val geo: Geo = Geo(),
    /** El control «Luna» (0 a 12; sin tocar, nada: ver `valorLuna`) y dónde la ha señalado el usuario (fracción de la foto). */
    val luna: Float? = null, val lunaEn: Pair<Float, Float>? = null,
    /** Capas y tomas de la doble exposición, de abajo arriba; y la versión de lo pintado con el pincel (solo con la foto abierta: la máscara va en su archivo). */
    val capas: List<Capa> = emptyList(), val mascara: Int = 0,
    /** «Tamaño» de la zona de la luna (−6 a 6) y «Resplandor», la luz que se le deja o se le añade alrededor (0 a 12). */
    val lunaTam: Float = 0f, val lunaLuz: Float = 0f
) {
    private val look get() = filtro?.let { Datos.todos[it] }?.d ?: emptyMap()
    /** Tu valor, sin lo que pone el look. */
    fun mio(id: String) = v[id] ?: Datos.porId.getValue(id).def
    private fun aporte(id: String): Float { val x = look[id] ?: return 0f; if (id in Datos.tonos) return 0f; val g = if (id == "grain") fGrain else if (id in Datos.granoIds && fGrain <= 0f) 0f else 1f; return (x - Datos.porId.getValue(id).def) * fuerza * g }
    /** Lo que se enseña en el deslizador: tu valor más el del look. */
    fun ve(id: String): Float { val a = Datos.porId.getValue(id); if (id in Datos.tonos && id !in v) look[id]?.let { return it }; return (mio(id) + aporte(id)).coerceIn(a.min, a.max) }
    fun con(id: String, x: Float): Edicion { val a = Datos.porId.getValue(id); val m = if (id in Datos.tonos) x else x - aporte(id); return copy(v = if (kotlin.math.abs(m - a.def) < 1e-6f) v - id else v + (id to m)) }
    fun con(m: Map<String, Float>) = m.entries.fold(this) { e, (k, x) -> e.con(k, x) }
    fun sin(ids: Collection<String>) = copy(v = v - ids.toSet())
    fun tocado(ids: Collection<String>) = ids.any { it in v }
    fun conFiltro(id: String?) = copy(filtro = id, fuerza = 1f, caracter = 0f, calidez = 0f, fxBlur = 1f, fxPal = 0, fxGrain = 1f, fxSharp = Datos.nitido(id), fxSil = 0f, fGrain = if (id?.let { Datos.todos[it] }?.d?.containsKey("grain") == true && mio("grain") > 0f) 0f else 1f)
    val conMarco get() = ve("frStyle") > 0.5f && ve("frThick") > 0.001f
    val limpia get() = this == Edicion()
    /** Lo que vale ahora el control «Luna». Sin tocarlo, solo actúa con los filtros de VSCO (son los que la queman). */
    val valorLuna get() = luna ?: if (filtro != null && Datos.filtros.any { it.id == filtro }) LUNA * minOf(1f, maxOf(0f, fuerza) * 4) else 0f
    val conLuna get() = luna != null || lunaEn != null || lunaTam != 0f || lunaLuz != 0f
    fun sinLuna() = copy(luna = null, lunaEn = null, lunaTam = 0f, lunaLuz = 0f)
    /** Esta edición puesta en otra foto: el recorte, el sitio de la luna, las fotos de las capas, las tomas y lo pintado son de cada una. */
    fun para(otra: Edicion): Edicion { val suyas = otra.capas.filter { it.clase == "photo" }; val caben = Capa.MAX - suyas.count { it.encima }; return copy(geo = otra.geo, lunaEn = otra.lunaEn, mascara = otra.mascara, capas = suyas + capas.filter { it.clase != "photo" }.take(maxOf(0, caben))) }
    /** ¿Hace falta saber dónde está la persona? */
    val usaSujeto get() = filtro?.startsWith("fx:") == true && (fxSharp > 0f || fxSil > 0f || filtro.startsWith("fx:impreso")) || capas.any { it.ve && (it.esToma && it.modo == 22 || it.encima && it.look?.let { l -> l.startsWith("fx:impreso") || l.endsWith("-sujeto") } == true) }

    /** Para el motor: lo mismo que se guarda y, además, la versión de lo pintado. */
    fun paraMotor() = json(true)
    fun json(motor: Boolean = false): String = JSONObject().apply {
        if (motor && mascara != 0) put("maskVer", mascara); if (capas.isNotEmpty()) put("layers", JSONArray(capas.map { it.json() }))
        put("values", JSONObject().also { o -> v.forEach { (k, x) -> o.put(k, x.toDouble()) } }); filtro?.let { put("filterId", it) }
        put("strength", fuerza.toDouble()); put("fChar", caracter.toDouble()); put("fWarm", calidez.toDouble()); put("fxBlur", fxBlur.toDouble()); put("fxPal", fxPal); put("fxGrain", fxGrain.toDouble()); put("fxSharp", fxSharp.toDouble()); put("fxSil", fxSil.toDouble()); put("fGrain", fGrain.toDouble())
        luna?.let { put("moon", it.toDouble()) }; if (lunaTam != 0f) put("moonSize", lunaTam.toDouble()); if (lunaLuz != 0f) put("moonGlow", lunaLuz.toDouble()); lunaEn?.let { put("moonAt", JSONArray(listOf(it.first.toDouble(), it.second.toDouble()))) }
        put("curves", JSONObject().also { o -> listOf("m", "r", "g", "b").forEachIndexed { i, k -> o.put(k, JSONArray(curvas[i].map { JSONArray(listOf(it.first.toDouble(), it.second.toDouble())) })) } })
        put("geo", JSONObject().apply { put("angle", geo.angulo.toDouble()); put("quarter", geo.cuarto); put("flip", geo.espejo); put("aspect", geo.aspecto); put("w", geo.w.toDouble()); put("h", geo.h.toDouble()); put("ox", geo.ox.toDouble()); put("oy", geo.oy.toDouble()) })
    }.toString()

    companion object {
        fun de(s: String): Edicion = runCatching {
            val j = JSONObject(s)
        fun f(o: JSONObject, k: String, d: Float) = o.optDouble(k, d.toDouble()).toFloat()
        val g = j.optJSONObject("geo") ?: JSONObject(); val c = j.optJSONObject("curves")
            Edicion((j.optJSONObject("values")?.numeros() ?: emptyMap()).filter { (k, x) -> Datos.porId[k]?.let { a -> kotlin.math.abs(a.def - x) > 1e-6f } ?: false }, if (j.isNull("filterId")) null else j.optString("filterId").ifEmpty { null },
                f(j, "strength", 1f), f(j, "fChar", 0f), f(j, "fWarm", 0f), f(j, "fxBlur", 1f), j.optInt("fxPal"), f(j, "fxGrain", 1f), f(j, "fxSharp", 0f), f(j, "fxSil", 0f), f(j, "fGrain", 1f),
                listOf("m", "r", "g", "b").map { k -> c?.optJSONArray(k)?.mapa { val p = it as JSONArray; p.getDouble(0).toFloat() to p.getDouble(1).toFloat() }?.takeIf { it.size >= 2 } ?: RECTA },
                Geo(f(g, "angle", 0f), g.optInt("quarter"), g.optBoolean("flip"), g.optString("aspect", "orig"), f(g, "w", 0f), f(g, "h", 0f), f(g, "ox", 0f), f(g, "oy", 0f)),
                if (j.has("moon") && !j.isNull("moon")) f(j, "moon", 0f).coerceIn(0f, 12f) else null, j.optJSONArray("moonAt")?.takeIf { it.length() == 2 }?.let { it.getDouble(0).toFloat() to it.getDouble(1).toFloat() },
                j.optJSONArray("layers")?.mapa { (it as? JSONObject)?.let { c -> Capa.de(c) } }?.filterNotNull() ?: emptyList(),
                lunaTam = f(j, "moonSize", 0f).coerceIn(-6f, 6f), lunaLuz = f(j, "moonGlow", 0f).coerceIn(0f, 12f))
        }.getOrDefault(Edicion())
    }
}

private fun dosLados(a: Ajuste) = a.def > a.min + 1e-6f && a.def < a.max - 1e-6f
/** El número que se lee en pantalla, como en VSCO: −6…+6 si va a los dos lados, 0…12 si solo sube. */
fun enPantalla(x: Float, a: Ajuste): Float = if (a.paso >= 1f) x else if (dosLados(a)) (if (x >= a.def) (x - a.def) / (a.max - a.def) * 6 else (x - a.def) / (a.def - a.min) * 6) else (x - a.min) / (a.max - a.min) * 12
/** Al revés: de lo que se escribe en pantalla al número del motor. */
fun delPantalla(y: Float, a: Ajuste): Float = (if (a.paso >= 1f) y else if (dosLados(a)) a.def + y / 6 * (if (y >= 0) a.max - a.def else a.def - a.min) else a.min + y / 12 * (a.max - a.min)).coerceIn(a.min, a.max)
fun valor(x: Float, a: Ajuste): String {
    if (a.paso >= 1f) return Math.round(x).toString()
    val y = Math.round(enPantalla(x, a) * 10) / 10f; if (kotlin.math.abs(y) < 0.05f) return "0"
    val s = "%.1f".format(java.util.Locale.ROOT, kotlin.math.abs(y)).replace('.', ','); return if (y < 0) "−$s" else if (dosLados(a)) "+$s" else s
}

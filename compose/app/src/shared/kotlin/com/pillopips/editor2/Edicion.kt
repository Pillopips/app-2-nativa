package com.pillopips.editor2

import org.json.JSONArray
import org.json.JSONObject

data class Geo(val angulo: Float = 0f, val cuarto: Int = 0, val espejo: Boolean = false, val aspecto: String = "orig", val w: Float = 0f, val h: Float = 0f, val ox: Float = 0f, val oy: Float = 0f) {
    val recta get() = angulo == 0f && cuarto % 4 == 0 && !espejo && w == 0f && (aspecto == "orig" || aspecto == "free")
}
typealias Puntos = List<Pair<Float, Float>>
val RECTA: Puntos = listOf(0f to 0f, 1f to 1f)

/** La edición de una foto. Se guarda con el mismo JSON que la app de iPhone. */
data class Edicion(
    val v: Map<String, Float> = emptyMap(), val filtro: String? = null, val fuerza: Float = 1f, val caracter: Float = 0f, val calidez: Float = 0f, val fxBlur: Float = 1f, val fxPal: Int = 0, val fxGrain: Float = 1f,
    val fGrain: Float = 1f, val curvas: List<Puntos> = List(4) { RECTA }, val geo: Geo = Geo()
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
    fun conFiltro(id: String?) = copy(filtro = id, fuerza = 1f, caracter = 0f, calidez = 0f, fxBlur = 1f, fxPal = 0, fxGrain = 1f, fGrain = if (id?.let { Datos.todos[it] }?.d?.containsKey("grain") == true && mio("grain") > 0f) 0f else 1f)
    val conMarco get() = ve("frStyle") > 0.5f && ve("frThick") > 0.001f
    val limpia get() = this == Edicion()

    fun json(): String = JSONObject().apply {
        put("values", JSONObject().also { o -> v.forEach { (k, x) -> o.put(k, x.toDouble()) } }); filtro?.let { put("filterId", it) }
        put("strength", fuerza.toDouble()); put("fChar", caracter.toDouble()); put("fWarm", calidez.toDouble()); put("fxBlur", fxBlur.toDouble()); put("fxPal", fxPal); put("fxGrain", fxGrain.toDouble()); put("fGrain", fGrain.toDouble())
        put("curves", JSONObject().also { o -> listOf("m", "r", "g", "b").forEachIndexed { i, k -> o.put(k, JSONArray(curvas[i].map { JSONArray(listOf(it.first.toDouble(), it.second.toDouble())) })) } })
        put("geo", JSONObject().apply { put("angle", geo.angulo.toDouble()); put("quarter", geo.cuarto); put("flip", geo.espejo); put("aspect", geo.aspecto); put("w", geo.w.toDouble()); put("h", geo.h.toDouble()); put("ox", geo.ox.toDouble()); put("oy", geo.oy.toDouble()) })
    }.toString()

    companion object {
        fun de(s: String): Edicion = runCatching {
            val j = JSONObject(s)
        fun f(o: JSONObject, k: String, d: Float) = o.optDouble(k, d.toDouble()).toFloat()
        val g = j.optJSONObject("geo") ?: JSONObject(); val c = j.optJSONObject("curves")
            Edicion((j.optJSONObject("values")?.numeros() ?: emptyMap()).filter { (k, x) -> Datos.porId[k]?.let { a -> kotlin.math.abs(a.def - x) > 1e-6f } ?: false }, if (j.isNull("filterId")) null else j.optString("filterId").ifEmpty { null },
                f(j, "strength", 1f), f(j, "fChar", 0f), f(j, "fWarm", 0f), f(j, "fxBlur", 1f), j.optInt("fxPal"), f(j, "fxGrain", 1f), f(j, "fGrain", 1f),
                listOf("m", "r", "g", "b").map { k -> c?.optJSONArray(k)?.mapa { val p = it as JSONArray; p.getDouble(0).toFloat() to p.getDouble(1).toFloat() }?.takeIf { it.size >= 2 } ?: RECTA },
                Geo(f(g, "angle", 0f), g.optInt("quarter"), g.optBoolean("flip"), g.optString("aspect", "orig"), f(g, "w", 0f), f(g, "h", 0f), f(g, "ox", 0f), f(g, "oy", 0f)))
        }.getOrDefault(Edicion())
    }
}

/** El valor como en VSCO: −6…+6 si va a los dos lados, 0…12 si solo sube. */
fun valor(x: Float, a: Ajuste): String {
    if (a.paso >= 1f) return Math.round(x).toString()
    val dos = a.def > a.min + 1e-6f && a.def < a.max - 1e-6f
    var y = if (dos) (if (x >= a.def) (x - a.def) / (a.max - a.def) * 6 else (x - a.def) / (a.def - a.min) * 6) else (x - a.min) / (a.max - a.min) * 12
    y = Math.round(y * 10) / 10f; if (kotlin.math.abs(y) < 0.05f) return "0"
    val s = "%.1f".format(java.util.Locale.ROOT, kotlin.math.abs(y)).replace('.', ','); return if (y < 0) "−$s" else if (dos) "+$s" else s
}

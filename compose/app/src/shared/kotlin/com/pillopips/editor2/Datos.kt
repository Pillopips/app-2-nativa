package com.pillopips.editor2

import androidx.compose.ui.graphics.Color
import org.json.JSONArray
import org.json.JSONObject

class Ajuste(val id: String, val nombre: String, val min: Float, val max: Float, val paso: Float, val def: Float, val grupo: String)
class Preajuste(val id: String, val nombre: String, val grupo: String, val colores: List<String>, val d: Map<String, Float> = emptyMap(), val viejo: Boolean = false)
class Item(val id: String, val nombre: String)
class Opciones(val id: String, val nombres: List<String>, val cero: Int)
class Pieza(val id: String, val nombre: String, val icono: String, val items: List<Item>, val opciones: Opciones? = null, val semilla: String? = null)
class TipoGrano(val nombre: String, val p: Map<String, Float>)
class Trazo(val o: FloatArray, val relleno: Boolean, val linea: Boolean, val alfa: Float, val guiones: FloatArray)
class Herramienta(val id: String, val nombre: String, val icono: String, val ajustes: List<String> = listOf(id))

fun <T> JSONArray.mapa(f: (Any) -> T): List<T> = (0 until length()).map { f(get(it)) }
fun JSONObject.numeros(): Map<String, Float> = keys().asSequence().associateWith { getDouble(it).toFloat() }
private fun JSONArray.textos() = mapa { it.toString() }
private fun JSONArray.floats() = FloatArray(length()) { getDouble(it).toFloat() }

/** Las tablas de la app: las mismas que la de iPhone (las da el motor). */
object Datos {
    val ajustes: List<Ajuste> = JSONArray(Motor.tabla("params")).mapa { val j = it as JSONObject; Ajuste(j.getString("id"), j.getString("label"), j.getDouble("min").toFloat(), j.getDouble("max").toFloat(), j.getDouble("step").toFloat(), j.getDouble("def").toFloat(), j.getString("group")) }
    val porId = ajustes.associateBy { it.id }
    private val ui = JSONObject(Motor.tabla("ui"))
    val filtros: List<Preajuste> = JSONArray(Motor.tabla("filters")).mapa { val j = it as JSONObject; Preajuste(j.getString("id"), j.getString("name"), j.getString("col"), j.getJSONArray("c").textos()) }
    private val lk = JSONObject(Motor.tabla("looks"))
    private fun looks(k: String) = lk.getJSONArray(k).mapa { val j = it as JSONObject; Preajuste("look:$k:${j.getString("name")}", j.optString("t", j.getString("name")), k, j.getJSONArray("c").textos(), j.getJSONObject("d").numeros(), j.optBoolean("old")) }
    val pelicula = looks("film"); val tendencia = looks("trend"); val looks = looks("looks")
    val dream = listOf(
        Preajuste("fx:dream", "Dream", "Dream", listOf("#1b2a4a", "#c2443a", "#e7c39a")), Preajuste("fx:dream-sujeto", "Dream · sujeto nítido", "Dream", listOf("#1b2a4a", "#c2443a", "#f2e2c8")), Preajuste("fx:dream2", "Dream 2", "Dream", listOf("#26336a", "#b23b2b", "#e39640")), Preajuste("fx:dream2-sujeto", "Dream 2 · sujeto nítido", "Dream", listOf("#26336a", "#c2443a", "#f0c48a")),
        Preajuste("fx:impreso", "Impreso 70", "Impreso", listOf("#2a2220", "#3f7f86", "#e9c98a")), Preajuste("fx:impreso-rosa", "Impreso 70 · rosa", "Impreso", listOf("#2a2220", "#d9687a", "#f0b48c")), Preajuste("fx:impreso-arcoiris", "Impreso 70 · arcoíris", "Impreso", listOf("#4f8c9c", "#c7a04a", "#f08a86")))
    /** «Sujeto nítido» con el que empieza cada look: los «· sujeto nítido» y los Impreso, al máximo. */
    fun nitido(id: String?) = if (id != null && (id.endsWith("-sujeto") || id.startsWith("fx:impreso"))) 1f else 0f
    fun paletas(id: String) = paletas[id.removeSuffix("-sujeto")]
    private val conCaracter = setOf("Agfa", "Fuji", "Ilford", "Kodak")
    /** Todos los preajustes con sus títulos, en el orden de la lista de la ventana ancha. */
    val grupos: List<Grupo> by lazy { buildList {
        add(Grupo("Dream e Impreso", dream)); add(Grupo("Carácter y Calidez", filtros.filter { it.grupo in conCaracter })); filtros.filter { it.grupo !in conCaracter }.groupBy { it.grupo }.forEach { (t, l) -> add(Grupo(t, l)) }
        add(Grupo("Película", pelicula)); add(Grupo("Tendencia", tendencia)); add(Grupo("Looks", looks)) }.map { g -> Grupo(g.t, g.l.filter { !it.viejo }) }.filter { it.l.isNotEmpty() } }
    fun familia(p: Preajuste) = if (p.grupo in conCaracter) "${p.grupo} · Carácter y Calidez" else grupos.firstOrNull { g -> g.l.any { it.id == p.id } }?.t ?: "Look anterior"
    val todos: Map<String, Preajuste> = (filtros + pelicula + tendencia + looks + dream).associateBy { it.id }

    private fun items(a: JSONArray) = a.mapa { if (it is JSONArray) Item(it.getString(0), it.optString(1, it.getString(0))) else Item(it.toString(), porId[it.toString()]?.nombre ?: it.toString()) }
    private val iconosFx = mapOf("Flash" to "t-flash", "Resplandor" to "t-glow", "Dreamy" to "t-dream", "Halación" to "t-hal", "Fuga de luz" to "t-leak", "Polvo y arañazos" to "t-dust", "Aberración cromática" to "t-aber")
    val efectos: List<Pieza> = ui.getJSONArray("fx").mapa { val g = it as JSONArray; val n = g.getString(0)
        Pieza("fx-$n", n, iconosFx[n] ?: "t-dial", items(g.getJSONArray(2)), if (n == "Fuga de luz") Opciones("leakType", ui.getJSONArray("leakTypes").textos(), 0) else null, when (n) { "Fuga de luz" -> "leakSeed"; "Polvo y arañazos" -> "dustSeed"; else -> null }) }
    val piezasDream: List<Pieza> = ui.getJSONArray("dzPieces").mapa { val g = it as JSONArray; val o = g.optJSONArray(4)
        Pieza("dz-${g.getString(0)}", g.getString(1), g.getString(2), items(g.getJSONArray(3)), o?.let { x -> Opciones(x.getString(0), x.getJSONArray(1).textos(), x.getInt(2)) }) }
    val bandas: List<Pair<String, Color>> = ui.getJSONArray("bands").mapa { val g = it as JSONArray; g.getString(0) to hex(g.getString(1)) }
    val granos: List<TipoGrano> = ui.getJSONArray("grainTypes").mapa { val j = it as JSONObject; TipoGrano(j.getString("name"), j.getJSONObject("p").numeros()) }
    val marcos: List<String> = ui.getJSONArray("frStyles").textos()
    val sugeridos: List<FloatArray> = ui.getJSONArray("frSugg").mapa { (it as JSONArray).floats() }
    val iconos: Map<String, List<Trazo>> = JSONObject(Motor.tabla("icons")).let { j -> j.keys().asSequence().associateWith { k -> j.getJSONArray(k).mapa { val t = it as JSONObject; Trazo(t.getJSONArray("o").floats(), t.getBoolean("f"), t.getBoolean("s"), t.getDouble("a").toFloat(), t.getJSONArray("d").floats()) } } }

    val granoIds = ajustes.filter { it.grupo == "Grano" || it.grupo == "Grano avanzado" }.map { it.id }
    val hslIds = ajustes.filter { it.id.startsWith("hsl") }.map { it.id }
    val marcoIds = listOf("frStyle", "frThick", "frFit", "frHue", "frSat", "frLum", "frRound", "frShadow", "frRough", "frSeed")
    val divididoIds = listOf("shHue", "shSat", "midHue", "midSat", "hiHue", "hiSat")
    val herramientas = listOf(
        Herramienta("crop", "Ajustar", "i-crop", emptyList()), Herramienta("double", "Doble exposición", "i-layers", emptyList()), Herramienta("exposure", "Exposición", "t-exp"), Herramienta("contrast", "Contraste", "t-contrast"), Herramienta("sharpen", "Afilar", "t-sharp"),
        Herramienta("clarity", "Claridad", "t-clar"), Herramienta("saturation", "Saturación", "t-sat"), Herramienta("vibrance", "Vibrance", "t-vib"), Herramienta("highlights", "Altas luces", "t-high"), Herramienta("shadows", "Sombras", "t-shadows"),
        Herramienta("whites", "Blancos", "t-whites"), Herramienta("blacks", "Negros", "t-blacks"), Herramienta("luna", "Luna", "t-moon", emptyList()), Herramienta("wb", "Balance de blancos", "t-temp", listOf("temp", "tint")), Herramienta("skinT", "Tono de piel", "t-skin", listOf("skin", "skinRange")),
        Herramienta("vignette", "Estampa", "t-vig"), Herramienta("grainT", "Grano", "i-grain", granoIds), Herramienta("fade", "Descoloración", "t-fade"), Herramienta("rolloff", "Suavizar luces", "t-roll"), Herramienta("split", "Tono dividido", "t-split", divididoIds),
        Herramienta("borders", "Bordes", "i-frame", marcoIds), Herramienta("hsl", "HSL", "t-hsl", hslIds), Herramienta("curves", "Curvas", "i-curves", emptyList()), Herramienta("brush", "Sub y sobreexposición", "i-brush", emptyList()))

    private val paletas: Map<String, List<Pair<String, List<String>>>> = mapOf(
        "fx:dream" to listOf("Original" to listOf("#1b4a7a", "#b01c14", "#ffcc94"), "Petróleo" to listOf("#125c58", "#b01c14", "#ffd699"), "Violeta" to listOf("#3a1c8a", "#c22a50", "#ffc7b8"), "Brasa" to listOf("#5a0f22", "#d0480e", "#ffc26b"), "Esmeralda" to listOf("#0f5a34", "#b8300e", "#ffe08f"), "Térmico" to listOf("#c8200e", "#f0c020", "#86e6d0")),
        "fx:dream2" to listOf("Original" to listOf("#3b4a86", "#b23b2b", "#e39640"), "Petróleo" to listOf("#265474", "#b4382f", "#de924e"), "Violeta" to listOf("#46488d", "#b53630", "#ec846a"), "Brasa" to listOf("#3e4e5e", "#aa4224", "#d89248"), "Esmeralda" to listOf("#2e5652", "#ba3419", "#c49a22"), "Térmico" to listOf("#b83321", "#d88a2a", "#88ce96")),
        "fx:impreso-arcoiris" to listOf("Clásico" to listOf("#4a86a2", "#809c52", "#e69642", "#fd8282"), "Petróleo" to listOf("#185264", "#548082", "#da625c", "#face96"), "Violeta" to listOf("#2c3e7a", "#a654a6", "#fa8484", "#ffb884"), "Brasa" to listOf("#48264a", "#c83c40", "#fca642", "#ffd874"), "Esmeralda" to listOf("#1e4e66", "#42a06c", "#ced268", "#fce28a"), "Térmico" to listOf("#543674", "#f27432", "#deda54", "#80e2d6"), "Pastel" to listOf("#acaad8", "#b8dcba", "#f4e6b0", "#ffb0b4")))

    /** Ajustes que no se suman: si no los has tocado, manda el look. */
    val tonos = setOf("leakHue", "leakAngle", "leakType", "leakSeed", "dustSeed", "shHue", "hiHue", "midHue", "dzMode", "dzAngle", "dzFocusPos", "dzTintHue", "dzGlowMode", "dzGlowHue", "dzHalHue", "dzGrainMode", "frStyle", "frThick", "frHue", "frSat", "frLum", "frRound", "frShadow", "frRough", "frSeed")
}

fun hex(s: String): Color { val v = s.removePrefix("#").toLong(16); return Color((0xff000000 or v).toInt()) }
fun luma(s: String): Float { val c = hex(s); return 0.299f * c.red + 0.587f * c.green + 0.114f * c.blue }

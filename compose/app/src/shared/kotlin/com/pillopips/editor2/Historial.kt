package com.pillopips.editor2

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp

/** Algo que se le ha hecho a la foto, y cómo quitarlo sin tocar lo demás. Como el Historial del iPhone. */
class Cambio(val id: String, val icono: String, val titulo: String, val valor: String, val quita: (Modelo) -> Unit)

private fun uno(x: Float) = if (kotlin.math.abs(x) < 0.05f) "0" else "%.1f".format(java.util.Locale.ROOT, kotlin.math.abs(x)).replace('.', ',')
private fun iconoDe(id: String) = Datos.herramientas.firstOrNull { id in it.ajustes }?.icono ?: Datos.efectos.firstOrNull { p -> p.items.any { it.id == id } || p.opciones?.id == id || p.semilla == id }?.icono ?: "t-dial"
/** El nombre que tiene cada ajuste en la app; los que se llaman igual en dos sitios dicen de cuál son. */
private fun nombreDe(id: String): String = when {
    id.startsWith("hsl") -> "${Datos.bandas[id.last().digitToInt()].first} · ${when (id[3]) { 'H' -> "tono"; 'S' -> "saturación"; else -> "luminosidad" }}"
    id in Datos.granoIds -> if (id == "grain") "Grano" else "Grano · ${Datos.porId.getValue(id).nombre.lowercase()}"
    id.startsWith("dz") -> "Dream · ${Datos.porId.getValue(id).nombre.lowercase()}"
    else -> Datos.herramientas.firstOrNull { it.ajustes == listOf(id) }?.nombre ?: Datos.porId.getValue(id).nombre
}
private fun valorDe(e: Edicion, id: String): String {
    val o = (Datos.efectos + Datos.piezasDream).firstNotNullOfOrNull { p -> p.opciones?.takeIf { it.id == id } }; if (o != null) return o.nombres.getOrNull(opcionDe(e, o)) ?: ""
    return valor(if (id in Datos.tonos) e.ve(id) else e.mio(id), Datos.porId.getValue(id))
}
private fun recorte(g: Geo) = listOfNotNull(if (g.angulo != 0f) (if (g.angulo < 0) "−" else "+") + uno(g.angulo) + "°" else null, if (g.cuarto % 4 != 0) "girada ${(g.cuarto % 4 + 4) % 4 * 90}°" else null, if (g.espejo) "espejo" else null, if (g.w > 0 || g.aspecto != "orig") when (g.aspecto) { "free" -> "libre"; "orig" -> "original"; else -> g.aspecto } else null).joinToString(" · ")

/** Todo lo que lleva ahora la foto. */
fun cambios(m: Modelo): List<Cambio> = buildList {
    val e = m.edicion
    e.filtro?.let { f -> add(Cambio("filtro", "i-filters", Datos.todos[f]?.nombre ?: "Preajuste", uno(e.fuerza * 12)) { it.pon(it.edicion.conFiltro(null)) }) }
    Datos.ajustes.filter { it.id in e.v && it.id !in Datos.marcoIds }.forEach { a -> add(Cambio(a.id, iconoDe(a.id), nombreDe(a.id), valorDe(e, a.id)) { it.pon(it.edicion.sin(listOf(a.id))) }) }
    if (e.tocado(Datos.marcoIds)) add(Cambio("bordes", "i-frame", "Bordes", Datos.marcos.getOrNull(Math.round(e.ve("frStyle"))) ?: "") { it.pon(it.edicion.sin(Datos.marcoIds)) })
    if (e.conLuna) add(Cambio("luna", "t-moon", "Luna", uno(e.valorLuna)) { it.restableceLuna() })
    if (e.curvas.any { it != RECTA }) add(Cambio("curvas", "i-curves", "Curvas", "") { it.pon(it.edicion.copy(curvas = List(4) { RECTA })) })
    if (m.hayTrazos) add(Cambio("pincel", "i-brush", "Sub y sobreexposición", "") { it.borraTrazos() })
    if (e.encima.isNotEmpty()) add(Cambio("capas", "i-layers", "Capas", "${e.encima.size}") { it.pon(it.edicion.copy(capas = it.edicion.capas.filter { c -> !c.encima })) })
    if (e.tomas.isNotEmpty()) add(Cambio("doble", "i-layers", "Doble exposición", "${e.tomas.size + 1} tomas") { it.pon(it.edicion.copy(capas = it.edicion.capas.filter { c -> !c.esToma })) })
    if (!e.geo.recta) add(Cambio("recorte", "i-crop", "Ajustar", recorte(e.geo)) { it.pon(it.edicion.copy(geo = Geo())) })
}

/** Qué se hizo para pasar de `a` a `b`, y con cuánto. */
fun paso(a: Edicion, b: Edicion): Pair<String, String> {
    val l = ArrayList<Pair<String, String>>(); if (b.copy(mascara = 0) == Edicion() && a.copy(mascara = 0) != Edicion()) return "Restablecer todo" to ""
    if (a.filtro != b.filtro) l.add((b.filtro?.let { Datos.todos[it]?.nombre ?: "Preajuste" } ?: "Quitar el preajuste") to "")
    else if (a.fuerza != b.fuerza) l.add("Intensidad" to uno(b.fuerza * 12)) else if (a.caracter != b.caracter) l.add("Carácter" to uno(b.caracter)) else if (a.calidez != b.calidez) l.add("Calidez" to uno(b.calidez))
    else if (a.fxBlur != b.fxBlur) l.add("Desenfoque" to "${Math.round(b.fxBlur * 100)}") else if (a.fxGrain != b.fxGrain) l.add("Ruido" to "${Math.round(b.fxGrain * 100)}") else if (a.fxPal != b.fxPal) l.add("Paleta" to (b.filtro?.let { Datos.paletas(it) }?.getOrNull(b.fxPal)?.first ?: ""))
    else if (a.fxSharp != b.fxSharp) l.add("Sujeto nítido" to "${Math.round(b.fxSharp * 100)}") else if (a.fxSil != b.fxSil) l.add("Silueta" to "${Math.round(b.fxSil * 100)}")
    val ids = (a.v.keys + b.v.keys).filter { a.v[it] != b.v[it] }
    if (ids.isNotEmpty()) l.add(if (ids.size == 1 && ids[0] !in Datos.marcoIds) nombreDe(ids[0]) to valorDe(b, ids[0]) else if (ids.all { it in Datos.marcoIds }) "Bordes" to (Datos.marcos.getOrNull(Math.round(b.ve("frStyle"))) ?: "") else if (ids.all { it in Datos.granoIds }) "Grano" to "" else "Varios ajustes" to "")
    if (a.lunaLuz != b.lunaLuz) l.add("Luna · resplandor" to uno(b.lunaLuz)) else if (a.lunaTam != b.lunaTam) l.add("Luna · tamaño" to (if (b.lunaTam < -0.05f) "−" else if (b.lunaTam > 0.05f) "+" else "") + uno(b.lunaTam)) else if (a.luna != b.luna || a.lunaEn != b.lunaEn) l.add("Luna" to uno(b.valorLuna))
    if (a.curvas != b.curvas) l.add("Curvas" to ""); if (a.geo != b.geo) l.add("Ajustar" to recorte(b.geo)); if (a.capas != b.capas) l.add((if (a.tomas != b.tomas) "Doble exposición" else "Capas") to ""); if (a.mascara != b.mascara) l.add("Pincel" to "")
    return if (l.size == 1) l[0] else "Varios cambios" to ""
}

private const val NADA = "Todavía no has cambiado ningún ajuste de esta foto."
/** En el móvil: una hoja con lo que lleva la foto y una ✕ para quitar cada cosa. */
@Composable fun HojaHistorial(m: Modelo) { val l = cambios(m); Texto("Historial", 17f, peso = FontWeight.Bold)
    if (l.isEmpty()) Texto(NADA, 13f, C.apagado, lineas = 2, m = Modifier.padding(vertical = 14.dp)) else Column(Modifier.fillMaxWidth().padding(top = 8.dp).heightIn(max = 460.dp).verticalScroll(rememberScrollState())) {
        l.forEach { c -> Row(Modifier.fillMaxWidth().height(50.dp), Arrangement.spacedBy(14.dp), Alignment.CenterVertically) { Icono(c.icono, 21.dp, C.suave, 1.5f); Texto(c.titulo, 14.5f, m = Modifier.weight(1f)); Texto(c.valor, 13f, C.apagado); Boton("i-x", 17.dp, color = C.apagado) { c.quita(m) } } } } }

/** En el PC: lo que lleva la foto y, debajo, los pasos que se han dado, para volver a cualquiera. */
@Composable fun HistorialAncho(m: Modelo) = Column(Modifier.fillMaxWidth().padding(top = 16.dp)) { val l = cambios(m)
    Column(Modifier.padding(horizontal = 16.dp)) { Rotulo("Lo que lleva esta foto"); if (l.isEmpty()) Texto(NADA, 13f, D.apagado, lineas = 3, renglon = 19f) }
    l.forEach { c -> Row(Modifier.fillMaxWidth().height(34.dp).padding(start = 16.dp, end = 10.dp), Arrangement.spacedBy(10.dp), Alignment.CenterVertically) { Icono(c.icono, 18.dp, D.suave, 1.5f); Texto(c.titulo, 13f, D.texto, m = Modifier.weight(1f)); Texto(c.valor, 13f, D.apagado); BotonDibujo(Dibujos.equis, "Quitar", 28.dp, 28.dp, 14.dp, color = D.apagado) { c.quita(m) } } }
    Box(Modifier.padding(top = 16.dp, bottom = 16.dp).fillMaxWidth().height(1.dp).background(D.linea))
    Column(Modifier.padding(horizontal = 16.dp)) { Rotulo("Pasos"); Texto("Haz clic en uno para volver a él. Se borran al salir de la foto.", 12f, D.apagado, lineas = 2, renglon = 17f, m = Modifier.padding(bottom = 8.dp)) }
    // el último, arriba; los que se han deshecho, apagados
    val p = m.pasos; Column(Modifier.padding(horizontal = 8.dp)) { for (i in p.indices.reversed()) { val on = i == m.paso; val (t, v) = if (i == 0) "Al abrirla" to "" else paso(p[i - 1], p[i]); val c = if (on) Color.White else if (i > m.paso) D.no else D.suave
        Row(Modifier.fillMaxWidth().height(32.dp).pulsa(true, if (on) D.puesto else Color.Transparent, if (on) D.puesto else D.encima) { m.va(i) }.padding(horizontal = 8.dp), Arrangement.spacedBy(10.dp), Alignment.CenterVertically) { Box(Modifier.size(6.dp).clip(CircleShape).background(if (on) Color.White else D.pista)); Texto(t, 13f, c, if (on) FontWeight.SemiBold else FontWeight.Normal, Modifier.weight(1f)); Texto(v, 12f, if (i > m.paso) D.no else D.apagado) } } }
}

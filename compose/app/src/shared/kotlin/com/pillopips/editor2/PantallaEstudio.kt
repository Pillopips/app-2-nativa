package com.pillopips.editor2

import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.combinedClickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.io.File

/** Raíz: el Estudio (galería) o el editor. */
@Composable fun App(abrirYa: List<Entrada> = emptyList(), listo: () -> Unit = {}) {
    var modelo by remember { mutableStateOf<Modelo?>(null) }; val ambito = rememberCoroutineScope(); val mesa = remember { Mesa(ambito) }
    fun entra(l: List<Entrada>) { if (l.isNotEmpty()) ambito.launch { Mesa.enMarcha++; try {
        val n = mutableListOf<FotoGuardada>(); val aqui = mesa.carpeta
        l.forEachIndexed { i, e -> if (l.size > 1) mesa.aviso = "Añadiendo ${i + 1} de ${l.size}…"
            withContext(Dispatchers.IO) { runCatching { Estudio.importa(e) }.getOrNull() }?.let { f -> f.carpeta = e.carpeta?.let { Estudio.nuevaCarpeta(it) } ?: aqui; Estudio.anade(f, n.size); n.add(f); if (n.size % 25 == 0) Estudio.guarda() } }
        Estudio.guarda(); l.first().carpeta?.let { c -> Estudio.carpetas.firstOrNull { it.equals(c.trim(), true) }?.let { mesa.ve("c:$it") } }
        if (n.size < l.size) mesa.aviso = "${l.size - n.size} no se han podido añadir" else if (l.size > 1) mesa.aviso = "${n.size} fotos añadidas"
        // con una foto abierta no se deja a medias: las nuevas esperan en el Estudio
        modelo?.let { it.aviso = if (n.isEmpty()) "No se ha podido añadir" else if (n.size == 1) "Foto añadida al Estudio" else "${n.size} fotos añadidas al Estudio" }
        if (l.size == 1 && n.size == 1 && l[0].carpeta == null && modelo == null) modelo = Modelo(n[0])
    } finally { Mesa.enMarcha-- } } }
    LaunchedEffect(abrirYa) { if (abrirYa.isNotEmpty()) { entra(abrirYa); listo() } }
    // al cerrar la ventana con una foto abierta, se queda guardada como borrador
    SideEffect { Sistema.alCerrar = { modelo?.let { it.cierra(true); it.espera() } } }
    BoxWithConstraints(Modifier.fillMaxSize().background(C.fondo).sueltaCampo()) {
        val ancha = Sistema.escritorio && maxWidth >= ANCHA.dp; val m = modelo
        if (m != null) PantallaEditor(m, ancha) { modelo = null } else if (ancha) EstudioAncho(mesa, { entra(it) }) { modelo = Modelo(it) } else PantallaEstudio(mesa, { entra(it) }) { modelo = Modelo(it) }
    }
}

/** El Estudio en el móvil (y en el PC con la ventana estrecha). «Elegir», o mantener pulsada una foto, sirve para guardar, compartir o editar varias a la vez. */
@OptIn(ExperimentalFoundationApi::class)
@Composable fun PantallaEstudio(e: Mesa, importa: (List<Entrada>) -> Unit, abre: (FotoGuardada) -> Unit) {
    var eligiendo by remember { mutableStateOf(e.sel.isNotEmpty()) }; var hoja by remember { mutableStateOf("") }; val elige = Sistema.selector(importa); val archivos = Sistema.selectorArchivos(importa); val sel = e.sel
    fun elegidas() = Estudio.fotos.filter { it.id in e.sel }
    fun deja() { eligiendo = false; e.sel = emptySet() }
    Sistema.Atras(eligiendo) { deja() }; Sistema.Atras(hoja.isNotEmpty()) { hoja = "" }; Sistema.Despierta(e.trabajando)
    LaunchedEffect(e.aviso) { if (e.aviso.isNotEmpty() && !e.aviso.endsWith("…")) { delay(3500); e.aviso = "" } }
    Box(Modifier.fillMaxSize().safeDrawingPadding()) {
        Column {
            Row(Modifier.fillMaxWidth().height(56.dp).padding(horizontal = 8.dp), Arrangement.SpaceBetween, Alignment.CenterVertically) {
                Box(Modifier.width(84.dp)) { if (eligiendo) Boton("i-x") { deja() } else Boton("i-menu") { hoja = "info" } }
                Texto(if (!eligiendo) "Estudio" else if (sel.isEmpty()) "Elige fotos" else if (sel.size == 1) "1 elegida" else "${sel.size} elegidas", 17f, peso = FontWeight.Bold)
                Box(Modifier.width(84.dp), Alignment.CenterEnd) { if (Estudio.fotos.isNotEmpty()) { val todas = sel.size == Estudio.fotos.size
                    Box(Modifier.height(44.dp).toca { if (!eligiendo) eligiendo = true else e.sel = if (todas) emptySet() else Estudio.fotos.map { it.id }.toSet() }.padding(horizontal = 10.dp), Alignment.Center) { Texto(if (!eligiendo) "Elegir" else if (todas) "Ninguna" else "Todas", 15f, C.texto, FontWeight.SemiBold) } } }
            }
            if (Estudio.fotos.isEmpty()) Column(Modifier.fillMaxSize().toca(f = elige), Arrangement.Center, Alignment.CenterHorizontally) { Icono("i-open", 44.dp, C.tenue, 1.2f); Spacer(Modifier.height(14.dp)); Texto("Añade tu primera foto", 16f, C.suave, FontWeight.SemiBold); Texto(Sistema.pista, 13f, C.apagado, m = Modifier.padding(top = 6.dp)) }
            else LazyVerticalGrid(if (Sistema.escritorio) GridCells.Adaptive(170.dp) else GridCells.Fixed(3), Modifier.fillMaxWidth().weight(1f), contentPadding = PaddingValues(bottom = if (eligiendo) 12.dp else 96.dp), verticalArrangement = Arrangement.spacedBy(2.dp), horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                items(Estudio.fotos, key = { it.id }) { f ->
                    LaunchedEffect(f.id, f.id in Estudio.minis) { Estudio.leeMini(f) }; val on = f.id in sel; fun marca() { eligiendo = true; e.sel = if (f.id in e.sel) e.sel - f.id else e.sel + f.id }
                    // con un trabajo en marcha no se abre ninguna: el móvil no puede con las dos cosas
                    Box(Modifier.aspectRatio(0.75f).background(C.alto).combinedClickable(remember { MutableInteractionSource() }, null, onLongClick = { marca() }) { if (eligiendo) marca() else if (!e.trabajando) abre(f) }) {
                        Estudio.minis[f.id]?.let { Image(it, null, Modifier.fillMaxSize(), contentScale = ContentScale.Crop) }
                        if (!f.limpia) Icono("i-adjust", 16.dp, Color.White, 2f, Modifier.align(Alignment.BottomStart).padding(8.dp))
                        if (f.raw) MarcaRaw(Modifier.align(Alignment.TopStart).padding(7.dp))
                        if (on) Box(Modifier.fillMaxSize().background(Color.Black.copy(alpha = 0.45f)).border(3.dp, Color.White))
                        if (eligiendo) Box(Modifier.align(Alignment.TopEnd).padding(8.dp).size(24.dp).clip(CircleShape).background(if (on) Color.White else Color.Black.copy(alpha = 0.3f)).border(1.5.dp, Color.White, CircleShape), Alignment.Center) { if (on) Icono("i-check", 16.dp, Color.Black, 2.4f) }
                    }
                }
            }
            if (eligiendo) Row(Modifier.fillMaxWidth().height(64.dp).background(Color(0xff161618)), verticalAlignment = Alignment.CenterVertically) { val fs = elegidas(); val si = fs.isNotEmpty() && !e.trabajando; val una = fs.singleOrNull()?.takeIf { !it.edicion.value.limpia }
                @Composable fun boton(ic: String, t: String, on: Boolean, c: Color = C.texto, f: () -> Unit) = Column(Modifier.weight(1f).fillMaxHeight().alpha(if (on) 1f else 0.35f).toca(on, f), Arrangement.Center, Alignment.CenterHorizontally) { Icono(ic, 22.dp, c, 1.5f); Texto(t, 10.5f, c, FontWeight.Medium, Modifier.padding(top = 5.dp)) }
                boton("i-export", "Guardar", si) { hoja = "guardar" }
                // con una sola editada se copia; con las demás se pega lo copiado
                boton("i-layers", "Copiar edición", si && una != null) { una?.let { Estudio.portapapeles = it.edicion.value; e.aviso = "Edición copiada: elige dónde pegarla"; e.sel = emptySet() } }
                boton("i-check", "Pegar edición", si && Estudio.portapapeles != null) { Estudio.portapapeles?.let { c -> e.porCada(fs, "Aplicando", { "Edición pegada en ${e.cuantas(it)}" }) { f -> Estudio.pega(f, c) }; deja() } }
                boton("i-trash", "Eliminar", si, C.rojo) { hoja = "borrar" }
            }
        }
        if (!eligiendo) {
            if (!Sistema.escritorio) Box(Modifier.align(Alignment.BottomEnd).padding(end = 96.dp, bottom = 30.dp).height(48.dp).clip(CircleShape).background(C.alto3).toca(f = archivos).padding(horizontal = 18.dp), Alignment.Center) { Texto("Archivos y RAW", 14f, peso = FontWeight.SemiBold) }
            Box(Modifier.align(Alignment.BottomEnd).padding(24.dp).size(60.dp).clip(CircleShape).background(C.alto3).toca(f = elige), Alignment.Center) { Icono("i-plus", 28.dp) }
        }
        if (e.aviso.isNotEmpty()) Row(Modifier.align(Alignment.BottomCenter).padding(bottom = if (eligiendo) 80.dp else 98.dp).clip(CircleShape).background(C.alto3).border(1.dp, C.tenue, CircleShape).padding(horizontal = 16.dp).height(40.dp), Arrangement.spacedBy(14.dp), Alignment.CenterVertically) { Texto(e.aviso, 13f, peso = FontWeight.Medium); if (e.trabajando) Box(Modifier.fillMaxHeight().toca { e.para() }, Alignment.Center) { Texto("Parar", 13f, Color.White, FontWeight.Bold) } }
    }
    when (hoja) {
        "info" -> Hoja({ hoja = "" }) { Acerca() }
        "borrar" -> Hoja({ hoja = "" }) { val n = sel.size; Texto(if (n == 1) "¿Eliminar esta foto del Estudio?" else "¿Eliminar $n fotos del Estudio?", 17f, peso = FontWeight.Bold); Texto("Se pierde su edición. Las fotos de tu galería no se tocan.", 13f, C.apagado, lineas = 3, m = Modifier.padding(top = 10.dp, bottom = 6.dp)); FilaHoja("i-trash", "Eliminar", rojo = true) { hoja = ""; val x = elegidas(); deja(); Estudio.borra(x) } }
        "guardar" -> Hoja({ hoja = "" }) { val fs = elegidas(); var png by remember { mutableStateOf(false) }; var cal by remember { mutableStateOf(1) }; val q = listOf(85, 95, 100)[cal]
            Texto((if (Sistema.escritorio) "Guardar " else "Guardar o compartir ") + e.cuantas(fs.size), 18f, peso = FontWeight.Bold); Texto("Formato", 13f, C.suave, FontWeight.SemiBold, Modifier.padding(top = 18.dp, bottom = 8.dp)); Segmentos(listOf("JPG", "PNG"), if (png) 1 else 0) { png = it == 1 }
            Texto(if (png) "Sin pérdida; ocupa bastante más." else "Se ve igual en todas partes y ocupa poco.", 12f, C.apagado, m = Modifier.padding(top = 8.dp)); if (!png) { Texto("Calidad", 13f, C.suave, FontWeight.SemiBold, Modifier.padding(top = 16.dp, bottom = 8.dp)); Segmentos(listOf("Media", "Alta", "Máxima"), cal) { cal = it } }
            Row(Modifier.padding(top = 20.dp), Arrangement.spacedBy(10.dp)) {
                if (!Sistema.escritorio) BotonGrande("Compartir", false, Modifier.weight(1f)) { hoja = ""; deja(); val d = Sistema.paraCompartir(); val hechas = java.util.Collections.synchronizedList(mutableListOf<File>())
                    e.porCada(fs, "Preparando", { if (it == 1) "1 foto lista" else "$it fotos listas" }, { Sistema.comparte(hechas.toList()).let { t -> if (t.isNotEmpty()) e.aviso = t } }) { f -> hechas.add(libre(d, Estudio.nombreSalida(f, png)).apply { writeBytes(Estudio.exportada(f, png, q)) }) } }
                BotonGrande(Sistema.guardarTexto, true, Modifier.weight(1f)) { hoja = ""; deja(); e.porCada(fs, "Guardando", { if (it == 1) "1 foto guardada" else "$it fotos guardadas" }) { Estudio.exporta(it, png, q) } } } }
    }
}
/** Un archivo que no exista todavía: dos fotos se pueden llamar igual. */
private fun libre(d: File, n: String): File { var f = File(d, n); var k = 2; while (f.exists()) f = File(d, "${n.substringBeforeLast('.')} (${k++}).${n.substringAfterLast('.')}"); return f }

/** La marca de los RAW en la galería. */
@Composable fun MarcaRaw(m: Modifier) = Box(m.clip(RoundedCornerShape(4.dp)).background(Color.Black.copy(alpha = 0.55f)).padding(horizontal = 5.dp, vertical = 2.dp)) { Texto("RAW", 10f, Color.White, FontWeight.Bold) }

package com.pillopips.editor2

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.runtime.snapshots.Snapshot
import androidx.compose.ui.ExperimentalComposeUiApi
import androidx.compose.ui.ImageComposeScene
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.input.pointer.PointerButtons
import androidx.compose.ui.input.pointer.PointerEventType
import androidx.compose.ui.input.pointer.PointerKeyboardModifiers
import androidx.compose.ui.unit.Density
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.Runnable
import org.jetbrains.skia.EncodedImageFormat
import java.io.File
import java.util.concurrent.ConcurrentLinkedQueue
import kotlin.coroutines.CoroutineContext

/** Solo para GitHub (rama dev): maneja la ventana ancha sin pantalla, con clics de verdad, y guarda capturas. Uso: EDITOR2_CAPTURAS=carpeta «Editor 2» fotos… */
@OptIn(ExperimentalComposeUiApi::class)
object Prueba {
    private class Cola : CoroutineDispatcher() { val q = ConcurrentLinkedQueue<Runnable>(); override fun dispatch(context: CoroutineContext, block: Runnable) { q.add(block) }; fun vacia() { while (true) (q.poll() ?: return).run() } }

    fun corre(dir: File, fotos: List<File>) {
        dir.mkdirs(); Sonda.on = true; val cola = Cola(); var llegan by mutableStateOf(emptyList<Entrada>())
        var e = ImageComposeScene(1440, 900, Density(1f), cola) { Raiz(llegan) { llegan = emptyList() } }
        fun pinta() = run { cola.vacia(); Snapshot.sendApplyNotifications(); cola.vacia(); e.render(System.nanoTime()) }
        fun espera(ms: Long) { val fin = System.currentTimeMillis() + ms; while (System.currentTimeMillis() < fin) { pinta(); Thread.sleep(12) } }
        fun captura(n: String) { File(dir, "$n.jpg").writeBytes(pinta().encodeToData(EncodedImageFormat.JPEG, 86)!!.bytes); println("captura $n") }
        var baja = false; var derecho = false
        fun ev(t: PointerEventType, o: Offset, d: Offset = Offset.Zero, ctrl: Boolean = false) { if (t == PointerEventType.Press) baja = true; if (t == PointerEventType.Release) baja = false
            e.sendPointerEvent(t, o, d, buttons = PointerButtons(isPrimaryPressed = baja && !derecho, isSecondaryPressed = baja && derecho), keyboardModifiers = PointerKeyboardModifiers(isCtrlPressed = ctrl)); pinta() }
        fun clic(o: Offset, ctrl: Boolean = false) { ev(PointerEventType.Move, o); ev(PointerEventType.Press, o, ctrl = ctrl); ev(PointerEventType.Release, o, ctrl = ctrl); espera(60) }
        fun donde(t: String) = Sonda.sitios[t] ?: error("no está «$t»")
        fun arrastra(a: Offset, b: Offset, captura: String? = null) { ev(PointerEventType.Move, a); ev(PointerEventType.Press, a); for (i in 1..12) { ev(PointerEventType.Move, a + (b - a) * (i / 12f)); espera(12) }; captura?.let { captura(it) }; ev(PointerEventType.Release, b); espera(120) }
        fun quieto(max: Long = 180_000) { val fin = System.currentTimeMillis() + max; var n = 0; while (System.currentTimeMillis() < fin && n < 40) { espera(50); n = if (Motor.trabajando()) 0 else n + 1 } }
        fun paso(n: String, f: () -> Unit) = runCatching(f).onFailure { println("FALLO en $n: ${it.message}"); runCatching { captura("fallo-$n") } }

        // lo guardado por la versión anterior (o por la vuelta de antes) tiene que seguir ahí
        println("AL ABRIR: ${Estudio.fotos.size} fotos ${Estudio.fotos.map { "${it.nombre} [${it.carpeta ?: "-"}] ${if (it.edicion.value.limpia) "" else it.edicion.value.filtro ?: "editada"}" }} · carpetas ${Estudio.carpetas.toList()}")
        espera(800); if (fotos.isEmpty()) { espera(2500); quieto(); captura("90-segunda-vez"); println("FECHAS ${Estudio.fotos.map { it.fecha }}"); return }
        captura("01-estudio-vacio")
        paso("importar") { llegan = Sistema.lee(fotos); espera(3000); quieto(); captura("02-estudio") }
        paso("carpetas") { listOf("Viajes", "Retratos", "Noche").forEach { Estudio.nuevaCarpeta(it) }; espera(300); val n = Estudio.fotos.map { it.nombre }
            clic(donde(n[0]) - Offset(0f, 60f)); clic(donde(n[1]) - Offset(0f, 60f), true); captura("03-elegidas"); espera(500); arrastra(donde(n[1]) - Offset(0f, 60f), donde("Viajes"), "04-arrastrando"); check(Estudio.fotos.count { it.carpeta == "Viajes" } == 2) { "no se han movido" }
            Estudio.mueve(Estudio.fotos.drop(3).take(4).map { it.id }, "Noche"); espera(500); clic(donde("Últimas añadidas")); espera(200); captura("05-ordenar"); clic(donde("Por carpetas")); espera(300); captura("06-por-carpetas"); Estudio.orden = "nuevas"; espera(100); clic(donde("Viajes")); espera(200); captura("07-carpeta"); clic(donde("Todas las fotos")); espera(200) }
        paso("editor") { espera(500); val n = "jersey.png"; val o = donde(n) - Offset(0f, 60f); clic(o); clic(o); espera(1500); quieto(); captura("10-editor") }
        paso("preajuste") { clic(donde("Dream 2")); espera(500); quieto(); captura("11-dream2"); clic(donde("Carácter y Calidez")); espera(300); clic(donde("AU5")); espera(300); quieto(); captura("12-au5") }
        paso("rueda") { val o = donde("Contraste"); val antes = Estudio.abiertas.toList(); repeat(6) { ev(PointerEventType.Scroll, o + Offset(150f, 0f), Offset(0f, 1f)); espera(60) }; espera(300); captura("13-panel-abajo"); check(antes == Estudio.abiertas.toList()); listOf("Grano", "HSL", "Tono dividido").forEach { runCatching { clic(donde(it)) }; espera(80) }; repeat(6) { ev(PointerEventType.Scroll, Offset(240f, 500f), Offset(0f, 2f)); espera(60) }; espera(400); captura("14-panel-mas") }
        paso("control") { repeat(30) { ev(PointerEventType.Scroll, Offset(240f, 500f), Offset(0f, -3f)) }; espera(300); val y = donde("Exposición").y; arrastra(Offset(215f, y), Offset(265f, y)); quieto(); captura("15-exposicion"); clic(Offset(385f, y)); espera(200); captura("16-escribir-numero"); clic(Offset(700f, 870f)) }
        paso("foto") { repeat(5) { ev(PointerEventType.Scroll, Offset(700f, 420f), Offset(0f, -1f)); espera(40) }; espera(200); captura("17-ampliada"); clic(donde("Ajustada").let { it }, false) }
        paso("efectos") { runCatching { clic(donde("Ajustada")) }; clic(Offset(720f, 26f)); clic(donde("Efectos")); espera(300); captura("18-efectos") }
        paso("recortar") { clic(donde("Recortar")); espera(500); quieto(); clic(donde("4:5")); espera(300); quieto(); captura("19-recortar") }
        paso("bordes") { clic(donde("Bordes")); espera(300); clic(donde("Polaroid")); espera(300); quieto(); captura("20-bordes"); listOf("Escáner", "Tira 35 mm").forEachIndexed { i, n -> runCatching { clic(donde(n)) }.onFailure { println("MARCOS ${Datos.marcos}") }; espera(400); quieto(); captura("20-bordes-texto-$i") }; clic(donde("Polaroid")); espera(300); quieto() }
        paso("historial") { clic(donde("Historial")); espera(400); captura("20-historial"); val m = Sonda.sitios.keys.toList(); check("Bordes" in m && "Al abrirla" in m) { "falta algo en el historial" }; clic(donde("Al abrirla")); espera(400); quieto(); captura("20-historial-al-principio"); Sistema.teclas("rehacer"); repeat(20) { Sistema.teclas("rehacer"); espera(30) }; quieto(); captura("20-historial-al-final") }
        paso("organizar") { clic(donde("Ajustes")); espera(300); repeat(12) { ev(PointerEventType.Scroll, Offset(240f, 500f), Offset(0f, 3f)); espera(20) }; espera(300); clic(donde("Organizar los apartados")); espera(400); captura("20-organizar"); val a = donde("Curvas"); val x = donde("Orden de fábrica").x + 190; arrastra(Offset(x, a.y), Offset(x, a.y - 5 * 42), "20-organizando"); println("APARTADOS ${Estudio.ordenSecc.toList()}"); check(Estudio.ordenSecc.firstOrNull() == "Curvas") { "no se ha movido" }
            clic(donde("Preajustes")); espera(300); captura("20-organizar-preajustes"); Sistema.atras(); espera(300); repeat(12) { ev(PointerEventType.Scroll, Offset(240f, 500f), Offset(0f, -3f)) }; espera(300); captura("20-ajustes-ordenados"); Estudio.pon(Estudio.ordenSecc, emptyList()); espera(200) }
        paso("formulas") { clic(donde("Fórmulas")); espera(300); clic(donde("Guardar esta edición como fórmula")); espera(400); captura("21-formula"); Sistema.atras(); espera(200) }
        paso("guardar") { clic(donde("Guardar")); espera(300); captura("22-guardar"); Sistema.atras(); espera(200) }
        paso("salir") { clic(donde("Estudio")); espera(300); captura("23-salir"); clic(donde("Guardar borrador")); espera(1500); quieto(); captura("24-estudio-editada") }
        paso("pegar") { val v = Estudio.fotos.first { !it.edicion.value.limpia }; clic(donde(v.nombre) - Offset(0f, 60f)); espera(500); clic(donde("Copiar edición")); val o = Estudio.fotos.first { it.edicion.value.limpia }; clic(donde(o.nombre) - Offset(0f, 60f)); clic(donde("Pegar edición")); espera(2500); quieto(); captura("25-pegada"); check(!o.edicion.value.limpia) { "no se ha pegado" } }
        // capas, doble exposición y pincel (elegir un archivo abre una ventana de Windows, así que las fotos de encima se ponen antes de entrar)
        fun entra(n: String) { val o = donde(n) - Offset(0f, 60f); clic(o); clic(o); espera(1500); quieto() }
        fun sale() { clic(donde("Estudio")); espera(300); if (Sonda.sitios["Guardar borrador"] != null) runCatching { clic(donde("Guardar borrador")) }; espera(1500); quieto() }
        fun foto(n: String) = Estudio.fotos.first { it.nombre == n }
        val medio = Offset(414f + (1440f - 317 - 414) / 2, 470f)
        paso("capas") { val f = foto("gorra.png"); val otra = Estudio.guardaCapa(Estudio.original(foto("palmeras.png")).readBytes(), false); f.edicion.value = Edicion(capas = listOf(Capa.foto(otra))); entra("gorra.png"); clic(donde("Capas")); espera(500); quieto(); captura("40-capas") }
        paso("capa-foto") { clic(Offset(200f, donde("70% · Aclarar").y)); espera(400); quieto(); captura("41-capa-foto"); arrastra(medio, medio + Offset(120f, -60f)); quieto(); captura("42-capa-movida"); val c = Estudio.fotos.first { it.nombre == "gorra.png" }; println("CAPAS ${c.edicion.value.capas.size}") }
        paso("capa-filtro") { clic(donde("Otro filtro")); espera(500); captura("43-capa-filtro"); val y = donde("Normal").y - 14 - 10 - 268 + 40; clic(Offset(196f, y)); espera(500); quieto(); captura("44-capa-filtro-puesto"); val o = donde("Opacidad").y; arrastra(Offset(290f, o), Offset(330f, o)); quieto(); clic(donde("Fuga de luz")); espera(500); quieto(); captura("45-tres-capas")
            sale(); val e = foto("gorra.png").edicion.value; println("CAPAS guardadas: ${e.capas.map { "${it.titulo} ${it.op} ${it.modo} ${it.x} ${it.y}" }}"); check(e.capas.size == 3 && e.capas[0].x > 0.1f && e.capas[0].y > 0.02f && e.capas[1].look != null && e.capas[1].op != 0.5f) { "las capas no se han guardado bien" }; check(Edicion.de(e.json()) == e) { "no vuelve igual del archivo" }; val q = e.para(Edicion()); check(q.capas.size == 2) { "al pegar no pueden ir las fotos" }; captura("46-capas-en-el-estudio") }
        paso("doble") { val f = foto("rio.png"); f.edicion.value = Edicion().conToma(Estudio.guardaCapa(Estudio.original(foto("neon.png")).readBytes(), true)); entra("rio.png"); clic(donde("Capas")); espera(400); clic(donde("Doble exposición")); espera(500); quieto(); captura("47-doble"); clic(donde("Laboratorio")); espera(300); quieto(); arrastra(medio, medio + Offset(-90f, 0f)); quieto(); captura("48-doble-laboratorio"); sale(); val e = f.edicion.value; check(e.tomas.size == 1 && e.tomas[0].modo == 18 && e.tomas[0].x < -0.05f) { "la toma no se ha guardado bien: ${e.tomas}" } }
        paso("pincel") { val f = foto("lago.png"); entra("lago.png"); clic(donde("Pincel")); espera(400); captura("50-pincel"); for (i in 0 until 5) arrastra(medio + Offset(-150f, -190f + i * 22f), medio + Offset(150f, -190f + i * 22f), if (i == 2) "51-pintando" else null); quieto(); captura("52-pintado")
            clic(donde("Sobreexponer")); repeat(3) { arrastra(medio + Offset(-100f, 160f), medio + Offset(100f, 160f)) }; quieto(); captura("53-aclarado"); repeat(3) { Sistema.teclas("deshacer"); espera(120) }; quieto(); captura("54-deshecho"); Sistema.teclas("rehacer"); espera(300); quieto()
            repeat(4) { ev(PointerEventType.Scroll, medio, Offset(0f, -1f)); espera(40) }; derecho = true; arrastra(medio, medio + Offset(160f, 90f)); derecho = false; captura("55-ampliada-y-movida"); Sistema.teclas("ajusta"); sale(); check(f.pintada && !f.limpia) { "lo pintado no se ha guardado" }; captura("56-pintada-en-el-estudio")
            entra("lago.png"); captura("57-pintada-al-volver"); clic(donde("Pincel")); espera(300); clic(donde("Quitar todo lo pintado")); espera(300); quieto(); captura("58-sin-pintar"); sale(); check(!f.pintada) { "lo pintado sigue ahí" } }
        // dos fotos con luna (compose/pruebas): una la ve sola; la otra, creciente, hay que señalarla
        paso("luna") {
            fun abre(n: String) { val o = donde(n) - Offset(0f, 60f); clic(o); clic(o); espera(1500); quieto() }
            /** Un punto de la foto (de 0 a 1) en la ventana. */
            fun enFoto(x: Float, y: Float): Offset { val iz = 414f + 28; val an = 1440f - 317 - 28 - iz; val ar = 53f + 24; val al = 900f - 34 - ar; val w = 1547f; val h = 1600f; val k = minOf(an / w, al / h); return Offset(iz + an / 2 + (x - 0.5f) * w * k, ar + al / 2 + (y - 0.5f) * h * k) }
            fun abreLuna() { repeat(5) { ev(PointerEventType.Scroll, Offset(240f, 500f), Offset(0f, 1f)); espera(60) }; espera(300); clic(donde("Luna")); espera(500) }
            abre("luna.jpg"); clic(donde("Carácter y Calidez")); espera(300); clic(donde("AU1")); espera(300); quieto(); captura("30-luna-con-filtro")
            abreLuna(); captura("31-luna-control"); val y = donde("Resplandor").y - 30; arrastra(Offset(290f, y), Offset(338f, y)); quieto(); captura("32-luna-al-12"); arrastra(Offset(210f, y + 30), Offset(290f, y + 30)); quieto(); captura("32-luna-resplandor"); arrastra(Offset(250f, y + 60), Offset(300f, y + 60), "32-luna-tamano"); quieto()
            println("LUNA ${Estudio.fotos.size}")
            clic(enFoto(0.5f, 0.75f)); espera(900); captura("33-luna-ahi-no"); clic(enFoto(0.72f, 0.12f)); espera(700); captura("34-luna-senalada"); clic(donde("Restablecer la luna")); espera(400); quieto(); captura("35-luna-restablecida")
            clic(donde("Estudio")); espera(300); clic(donde("Guardar borrador")); espera(1500); quieto()
            abre("luna-creciente.jpg"); abreLuna(); espera(500); captura("36-creciente-no-la-ve"); clic(enFoto(0.41f, 0.15f)); espera(900); captura("37-creciente-senalada"); quieto()
            // sin filtro el control está a 0, y al señalarla sube a 8
            clic(donde("Restablecer todo")); espera(900); quieto(); captura("38-sin-filtro"); clic(enFoto(0.41f, 0.15f)); espera(900); quieto(); captura("39-sin-filtro-senalada")
            clic(donde("Estudio")); espera(300); clic(donde("Guardar borrador")); espera(1500); quieto(); val e = Estudio.fotos.first { it.nombre == "luna-creciente.jpg" }.edicion.value; println("LUNA señalada en ${e.lunaEn}, control ${e.luna}")
            check(e.lunaEn != null && e.luna == LUNA) { "no ha guardado la luna señalada" }; check(Edicion.de(e.json()) == e) { "no vuelve igual del archivo" }; val otra = e.para(Edicion()); check(otra.lunaEn == null && otra.luna == LUNA) { "el sitio de la luna se copia a otra foto" } }
        // un RAW de verdad: abrirlo, subirle las sombras y guardarlo
        paso("raw") { val f = Estudio.fotos.first { it.raw }; val o = donde(f.nombre) - Offset(0f, 60f); clic(o); clic(o); espera(2500); quieto(); captura("60-raw"); val y = donde("Sombras").y; arrastra(Offset(215f, y), Offset(300f, y)); quieto(); captura("61-raw-sombras"); clic(donde("AU5")); espera(300); quieto(); captura("62-raw-filtro"); sale()
            val t0 = System.currentTimeMillis(); val s = Motor.abre(Estudio.original(f).readBytes(), 2048); val m = Motor.medidas(s); val j = Motor.exporta(s, f.edicion.value.paraMotor(), false, 95); Motor.cierra(s); println("RAW ${f.nombre} ${m.toList()} exportado: ${j.size / 1024} KB en ${System.currentTimeMillis() - t0} ms, fecha ${Motor.fecha(j)}"); check(m[4] == 1f && j.size > 1_000_000) }
        paso("info") { clic(donde("Editor 2 · ${Sistema.version}")); espera(1200); captura("26-info"); clic(donde("Medir la velocidad con esta foto")); espera(500); captura("27-midiendo"); Sistema.atras() }
        // el aviso de versión nueva, con archivos de aquí en vez de GitHub y sin instalador (el cambio de verdad: compose/pruebas/actualizar.ps1)
        paso("actualizar") { val d = File(dir, "act").apply { mkdirs() }; val exe = File(d, "x.exe").apply { writeBytes(ByteArray(3_000_000) { it.toByte() }) }; val h = java.security.MessageDigest.getInstance("SHA-256").digest(exe.readBytes()).joinToString("") { "%02x".format(it) }; val a = Actualiza
            fun json(v: String, b: Long, h: String): String { val f = File(d, "v.json"); f.writeText("{\"version\":\"$v\",\"bytes\":$b,\"sha256\":\"$h\"}"); return f.toURI().toString() }
            fun hasta(f: Actualiza.Fase) { val fin = System.currentTimeMillis() + 8000; while (a.fase != f && System.currentTimeMillis() < fin) espera(50); check(a.fase == f) { "esperaba $f y está en ${a.fase} ${a.fallo}" } }
            check(a.esMayor("0.10.0", "0.9.0") && a.esMayor("1.0", "0.99.9") && !a.esMayor("0.10.0", "0.10.0") && !a.esMayor("0.10", "0.10.0") && !a.esMayor("0.9.5", "0.10.0")) { "no compara bien las versiones" }
            masAcerca = { BuscaActualizaciones() }; a.mia = "0.10.0"; val u = exe.toURI().toString(); var lanzadas = 0; a.lanza = { lanzadas++; ProcessBuilder("sleep", "3").start() }
            a.sitios = listOf(File(d, "no.json").toURI().toString(), u); clic(donde("Editor 2 · ${Sistema.version}")); espera(600); clic(donde("Buscar actualizaciones")); espera(700); captura("28-buscar-sin-internet"); check(a.fase == Actualiza.Fase.NADA && a.respuesta.startsWith("No se ha podido"))
            a.sitios = listOf(json("0.10.0", 1, h), u); clic(donde("Buscar actualizaciones")); espera(700); captura("28-buscar-al-dia"); check(a.respuesta.startsWith("Ya tienes"))
            a.sitios = listOf(json("0.11.0", 3_000_000, h), u); clic(donde("Buscar actualizaciones")); hasta(Actualiza.Fase.HAY); espera(200); captura("28-buscar-hay"); clic(donde("Ahora no")); check(a.fase == Actualiza.Fase.NADA); Sistema.atras(); espera(200)
            a.mira(false); hasta(Actualiza.Fase.HAY); espera(200); captura("29-aviso"); a.sitios = listOf(json("0.11.0", 3_000_000, h.reversed()), u); clic(donde("Actualizar")); hasta(Actualiza.Fase.FALLO); espera(200); captura("29-mala"); check(lanzadas == 0) { "ha lanzado una descarga mala" }
            a.sitios = listOf(json("0.11.0", 4_000_000, h), u); clic(donde("Volver a intentarlo")); espera(100); hasta(Actualiza.Fase.FALLO); check(lanzadas == 0)
            Mesa.enMarcha++; a.sitios = listOf(json("0.11.0", 3_000_000, h), u); espera(200); clic(donde("Volver a intentarlo")); hasta(Actualiza.Fase.ESPERA); espera(200); captura("29-espera"); check(lanzadas == 0); Mesa.enMarcha--; hasta(Actualiza.Fase.INSTALA); espera(200); captura("29-instalando"); check(lanzadas == 1); hasta(Actualiza.Fase.FALLO); espera(200); captura("29-no-ha-podido"); clic(donde("Ahora no")); espera(200); check(a.fase == Actualiza.Fase.NADA) }
        // la misma app en una ventana estrecha: es lo que se ve en el móvil
        paso("estrecha") { val fs = Estudio.fotos; e = ImageComposeScene(420, 860, Density(1f), cola) { App() }; Sonda.sitios.clear(); espera(1500); captura("70-movil-estudio"); clic(donde("Elegir")); espera(300); listOf(70f to 160f, 330f to 160f, 70f to 450f, 330f to 450f).forEach { (x, y) -> clic(Offset(x, y)); espera(60) }; captura("71-movil-elegidas")
            val d = File(System.getProperty("user.home"), "Pictures/Editor 2"); val antes = d.list()?.size ?: 0; clic(donde("Guardar")); espera(400); captura("72-movil-guardar"); clic(donde(Sistema.guardarTexto)); espera(700); captura("73-movil-guardando"); run { val fin = System.currentTimeMillis() + 90_000; while (System.currentTimeMillis() < fin && (d.list()?.size ?: 0) < antes + 4) espera(100); espera(600) }; captura("74-movil-guardadas"); val n = (d.list()?.size ?: 0) - antes; println("GUARDADAS $n de 4 (${fs.size} en el Estudio)"); check(n == 4) { "se han guardado $n" }
            espera(4000); clic(Offset(70f, 160f)); espera(1500); quieto(); clic(donde("Herramientas")); espera(500); captura("75-movil-editor"); clic(donde("Más")); espera(300); captura("76-movil-mas"); clic(donde("Organizar barra de herramientas")); espera(400); captura("77-movil-organizar"); val a = donde("Contraste"); arrastra(Offset(368f, a.y), Offset(368f, a.y - 3 * 48), "78-movil-organizando"); println("HERRAMIENTAS ${Estudio.ordenHerr.take(5)}"); check(Estudio.ordenHerr.firstOrNull() == "contrast") { "no se ha movido" }; Sistema.atras(); espera(300); captura("79-movil-ordenadas"); Estudio.pon(Estudio.ordenHerr, emptyList()); espera(200)
            clic(donde("Exposición")); espera(300); val y = donde("Exposición").y - 52; arrastra(Offset(200f, y), Offset(260f, y)); quieto(); Sistema.atras(); espera(300); clic(donde("Contraste")); espera(300); clic(Offset(395f, donde("Contraste").y)); espera(300); clic(donde("Más")); espera(200); clic(donde("Historial")); espera(300); captura("80-movil-historial") }
        println("FIN de las capturas")
    }
}

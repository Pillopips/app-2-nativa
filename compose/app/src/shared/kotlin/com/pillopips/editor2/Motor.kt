package com.pillopips.editor2

import java.nio.ByteBuffer

/** El motor en Rust (motor/src/puente.rs). Las sesiones son un número; hay que cerrarlas. */
object Motor {
    init { Sistema.cargaMotor() }
    external fun nombre(): String
    external fun tabla(n: String): String
    external fun abre(b: ByteArray, lado: Int): Long
    external fun cierra(s: Long)
    /** Ancho, alto, 1 si va en P3, 1 si se ha reducido y qué es: 0, foto normal; 1, RAW; 2, el JPG de la cámara (un RAW que no se sabe leer). */
    external fun medidas(s: Long): FloatArray
    external fun esRaw(b: ByteArray): Boolean
    /** `rapida`: 1, a la mitad de tamaño; 2, a la tercera parte: para mientras se mueve un control. */
    external fun vista(s: Long, edicion: String, todo: Boolean, rapida: Int, b: ByteBuffer): Long
    /** Dónde están las fotos de las capas. */
    external fun carpetaCapas(d: String)
    /** Una foto preparada para ir encima de otra: derecha, en sRGB y a lo sumo de `lado` píxeles, en JPG. */
    external fun paraCapa(b: ByteArray, lado: Int, calidad: Int): ByteArray
    /** Pincel: puntos de la vista (x, y, x, y…, de 0 a 1). `tam`, de 0 a 1. */
    external fun pinta(s: Long, edicion: String, xy: FloatArray, empieza: Boolean, tam: Float, oscurece: Boolean)
    /** Termina el trazo: es la versión `v` de lo pintado. Con un número negativo lo descarta. */
    external fun acabaTrazo(s: Long, v: Int)
    external fun borraTrazos(s: Long, v: Int)
    /** Lo pintado, para guardarlo con la foto (vacío si no hay nada), y al revés. */
    external fun mascara(s: Long, v: Int): ByteArray
    external fun ponMascara(s: Long, b: ByteArray): Boolean
    /** Va buscando a la persona por adelantado, a trocitos. Devuelve si queda algo por hacer. */
    external fun adelanta(s: Long): Boolean
    external fun miniatura(s: Long, filtro: String?, b: ByteBuffer): Long
    external fun exporta(s: Long, edicion: String, png: Boolean, calidad: Int): ByteArray
    external fun recorte(w: Int, h: Int, edicion: String): FloatArray
    /** La luna de esta edición: centro (fracción de la foto), radio (fracción del lado largo) y hasta dónde llega la zona, en radios, con «Tamaño» de −6 a 6 (13 números). Vacío si no hay. */
    external fun luna(s: Long, edicion: String): FloatArray
    /** La que hay donde se toca: lo mismo y, si no es la que ya veía la app, el sitio que hay que apuntar en la edición. */
    external fun tocaLuna(s: Long, x: Float, y: Float): FloatArray
    /** El nombre del archivo y su día («2026.12.24»), para los marcos con texto. `original`: el archivo tal cual, si se ha abierto ya en píxeles. */
    external fun nombra(s: Long, nombre: String, dia: String, original: ByteArray?)
    external fun subajustes(filtro: String): Int
    external fun comprueba(): String
    /** ¿Hay algo a medias en la gráfica? Solo para las pruebas. */
    external fun trabajando(): Boolean
    /** Miniatura (JPG) de una foto sin abrirla en la gráfica. */
    external fun mini(b: ByteArray, lado: Int): ByteArray
    /** Cuándo se hizo la foto, como 20261224183000; 0 si no lo dice. */
    external fun fecha(b: ByteArray): Long
    /** En qué se va el tiempo de una vista previa, en texto. */
    external fun desglose(s: Long, edicion: String): String
    /** Solo Windows: la ventana de «elegir carpeta». Devuelve su ruta, o nada si se cancela. */
    external fun eligeCarpeta(ventana: Long, titulo: String): String?
}

package com.pillopips.editor2

import java.nio.ByteBuffer

/** El motor en Rust (motor/src/puente.rs). Las sesiones son un número; hay que cerrarlas. */
object Motor {
    init { Sistema.cargaMotor() }
    external fun nombre(): String
    external fun tabla(n: String): String
    external fun abre(b: ByteArray, lado: Int): Long
    external fun cierra(s: Long)
    external fun medidas(s: Long): FloatArray
    /** `rapida`: a la mitad de tamaño, para mientras se mueve un control. */
    external fun vista(s: Long, edicion: String, todo: Boolean, rapida: Boolean, b: ByteBuffer): Long
    /** Va buscando a la persona por adelantado, a trocitos. Devuelve si queda algo por hacer. */
    external fun adelanta(s: Long): Boolean
    external fun miniatura(s: Long, filtro: String?, b: ByteBuffer): Long
    external fun exporta(s: Long, edicion: String, png: Boolean, calidad: Int): ByteArray
    external fun recorte(w: Int, h: Int, edicion: String): FloatArray
    /** La luna de esta edición: centro (fracción de la foto) y radio (fracción del lado largo). Vacío si no hay. */
    external fun luna(s: Long, edicion: String): FloatArray
    /** La que hay donde se toca: centro, radio y, si no es la que ya veía la app, el sitio que hay que apuntar en la edición. */
    external fun tocaLuna(s: Long, x: Float, y: Float): FloatArray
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

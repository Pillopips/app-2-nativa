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
    external fun vista(s: Long, edicion: String, todo: Boolean, b: ByteBuffer): Long
    external fun miniatura(s: Long, filtro: String?, b: ByteBuffer): Long
    external fun exporta(s: Long, edicion: String, png: Boolean, calidad: Int): ByteArray
    external fun recorte(w: Int, h: Int, edicion: String): FloatArray
    external fun subajustes(filtro: String): Int
    external fun comprueba(): String
}

package com.pillopips.editor2

import android.content.Intent
import android.net.Uri
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.runtime.mutableStateOf
import androidx.core.content.IntentCompat
import java.io.File

class MainActivity : ComponentActivity() {
    private val llegan = mutableStateOf<List<Entrada>>(emptyList())

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState); Sistema.app = applicationContext
        val neg = SystemBarStyle.dark(android.graphics.Color.TRANSPARENT); enableEdgeToEdge(neg, neg); if (savedInstanceState == null) recibe(intent)
        setContent { App(llegan.value) { llegan.value = emptyList() } }
    }
    override fun onNewIntent(intent: Intent) { super.onNewIntent(intent); recibe(intent) }

    /** Fotos que llegan con «Compartir» desde otra app. */
    private fun recibe(i: Intent) {
        val us = when (i.action) { Intent.ACTION_SEND -> listOfNotNull(IntentCompat.getParcelableExtra(i, Intent.EXTRA_STREAM, Uri::class.java)); Intent.ACTION_SEND_MULTIPLE -> IntentCompat.getParcelableArrayListExtra(i, Intent.EXTRA_STREAM, Uri::class.java) ?: emptyList(); else -> emptyList() }
        if (us.isNotEmpty()) Thread { val l = us.mapNotNull { Sistema.lee(it) }; runOnUiThread { llegan.value = l } }.start()
        // solo para la prueba automática de GitHub: mide con una foto que ya está en la carpeta de la app
        i.getStringExtra("prueba")?.let { n -> Thread { runCatching { val b = File(filesDir, n).readBytes(); val s = Motor.abre(b, Sistema.ladoVista); val m = Motor.medidas(s); Medida.corta(s, m[0].toInt(), m[1].toInt()); Motor.cierra(s); runOnUiThread { llegan.value = listOf(Entrada(n) { b }) } }.onFailure { println("EDITOR2-FALLO $it") } }.start() }
    }
}

# Carrete — estado

Cámara de película virtual. Va aparte de Editor 2, en la rama `carrete`, hasta que el usuario diga de juntarla.

**Ahora:** paso 1 (estudio) hecho el 24-12-2026. **No hay nada de la app.** Se espera a que el usuario vea las pruebas y diga si se sigue.

- Pruebas con fotos (privadas, solo las abre el usuario): https://claude.ai/artifact/1UroqoYAyzv5GUMGmUSE49
- C-41 es solo la idea que le llamó la atención, no el modelo a copiar (lo dijo él). La referencia es la película real.
- No subir aquí las capturas de C-41.

## Qué salió
Diferencia media de color con Gold 200 real, en 3 escenas (0 = idéntico). El color de cada escena se afinó sin ella; solo se le ajustan luz y velo:

| | tal cual | igualando brillo y tinte |
|---|---|---|
| Carrete (motor propio) | 5,8 | 4,9 |
| Fotufilm, escáner | 7,6 | 5,6 |
| Fotufilm, papel | 8,8 | 8,5 |
| Editor 2, KG2 | 9,0 | 7,0 |
| Editor 2, Gold 200 | 9,3 | 6,6 |
| Digital sin tocar | 9,3 | 6,3 |

La película real y Carrete pasan por el mismo escáner virtual: la primera columna favorece a Carrete.

- **Decisión propuesta:** motor propio. De Fotufilm solo las curvas de Gold 200 (citar; perfil CC BY-SA 4.0).
- **Límites:** azules intensos (tiran a violeta), piel y noche sin contrastar, halo sin medir, otras películas sin fotos reales con las que afinar.
- **Sin probar:** RAW Bayer de iPhone (no se encontró ninguno libre), tiempo en el teléfono (cálculo: 1–2 s por foto a 12 MP, 3–6 s a 48 MP) y exposición contra película real (se probó de −2 a +3 cambiando la luz del RAW).

## Cómo funciona (`carrete/estudio/motor.py`)
1. Luz del RAW en Rec.2020 lineal, balance de luz de día → exposición de cada capa (matriz `M`), con el halo rojo y la difusión sumados a la luz.
2. Curva publicada de cada capa, influencia entre capas (`K`) y mezcla de tintes (`B`): densidad del negativo.
3. Grano: número de granos revelados por píxel (Poisson) según la densidad, con el tamaño y la cantidad medidos en los negativos.
4. Escáner: coloca los medios, sigue el gris (en sombras deja la calidez medida) y aplica la curva aprendida de tres copias de un Noritsu (`nori.py`).

Los números, en `carrete/estudio/gold200.json` (CC BY-SA 4.0).

## Repetir el estudio
Los programas usan las rutas de aquel chat (`/home/claude/est`, `/home/claude/ext`): cambiarlas. Orden: `film.py`, `real.py`, `dig.py`, `corr.py`, `datos_lisas.py`, `mano.py`, `ajuste.py`, `nori.py`, `grano_mide.py`, `grano_fit.py`, `comp2.py`, `e2.py`, `medida.py`, `nuevas.py`.

- Película real: https://github.com/DhaliwalX/gold200-dataset (555 MB, CC BY-SA 4.0).
- Fotufilm en Linux sin gráfica: compilar `film-engine` con `slangc` y usar SwiftShader (`FILM_VULKAN_LIBRARY`, `FILM_VULKAN_ALLOW_SOFTWARE=1`); con llvmpipe se cierra solo.
- RAW de prueba: `immich-app/test-assets`, `drewnoakes/metadata-extractor-images`, `lclevy/canon_cr3`.
- Cómo reacciona el Gold 200 real a la exposición: https://www.dehancer.com/learn/articles/how-films-behave-at-different-exposures-kodak-gold-200

## Lo siguiente, si dice que sí
App aparte (nombre e identificador propios) con 4 películas. Pedirle una foto Bayer y otra ProRAW de la misma escena para compararlas.

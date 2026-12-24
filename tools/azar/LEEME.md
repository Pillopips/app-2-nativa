# El azar de las fugas de luz

`dl_sh1` (DreamLeakSkin.h) decide la forma de la fuga «Aleatoria» con una cuenta en la que el último bit lo cambia todo, y cada gráfica redondea y ordena las operaciones a su manera. Por eso la misma semilla daba otra fuga en Android y PC.

- `azar.metal` y `main.swift` sacan los números y las fugas de una gráfica de Apple de verdad (workflow «Prueba del azar de las fugas», rama `dev`), también con los sombreadores `develop` y `capas` de la app (`datos.json` son sus datos de entrada).
- Con eso se vio en qué orden lo hace: con la clave fija en el código (1, 91 y 92) junta las constantes, `fma(semilla, A·K, C)`; con las demás, `fma(k, B, s·A)·K`; y el producto escalar es `fma(p2, q2, fma(p1, q1, p0·q0))`.
- El mismo cálculo está en `motor/src/azar.rs` (Android y PC: el sombreador lee los números ya hechos) y en `tools/procesador/build.py`. Las 24 fugas de prueba dan lo mismo que la gráfica de Apple.
- Si algún día se cambia `leakLightV`, volver a pasar la prueba: el compilador de Apple podría ordenar las cuentas de otra forma.

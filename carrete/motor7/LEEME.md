# motor7: el banco con el que se corrigió el revelado de la 0.5

- `lote.py` + `lista.py`: 52 escenas libres (día, contraluz, ocaso, noche, interior, gente, flash). `luz(i)` lee la foto y con `deshaz` le quita lo que le hizo el móvil. **El lector de antes aplanaba la luz dos veces, y por eso los fallos no se veían en las pruebas.** Si se cambia, comprobarlo con el RAW y el HEIC de la misma escena.
- `pase.py NOMBRE`: todas las escenas por todos los carretes. `tira.py`, `cruza.py`, `hoja.py`: hojas para mirarlas juntas.
- `control2.py pase1 pase2`: busca velo, fotos pálidas, quemadas, cielos morados y falta de color, comparando con la luz de partida. Con la 0.4, 248 avisos en los 10 carretes de color; con la 0.5, 9. Tri-X y HP5, igual que estaban.
- `natural.py` → `parche4.py`: la tabla de color a espectro, corregida con cielos, hojas y luces de verdad (antes solo salía de pigmentos y el cielo se iba al morado).
- `firma.py`: el carácter de cada negativo en la copia (`/firma` en `peliculas.bin`).
- `app2.py`: el motor de la app desde Python. Compilar: `g++ -O3 -march=native -ffast-math -std=c++17 -shared -fPIC app/Motor/motor.cpp`.

Las fotos (imazen-26, dominio público, y retratos de Unsplash) no se suben. **Las del usuario, tampoco.**

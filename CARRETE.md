# Carrete — estado

Cámara de película virtual. Va aparte de Editor 2, en la rama `carrete`, hasta que el usuario diga de juntarla.

**Ahora (24-12-2026):** las pruebas del motor 4 le convencieron y pidió construir ya una app de prueba. **Hecha la 0.1** (`carrete/app/`). Se espera a que la pruebe en su iPhone.

- IPA (enlace fijo): https://github.com/Pillopips/app-2-nativa/releases/download/carrete-latest/Carrete.ipa (se instala con Sideloadly; es otra app: `com.pillopips.carrete`)
- Pruebas (privadas): https://claude.ai/artifact/2Jbi9qzZhuii793d2zUHeP (14 fotos en grande, prueba a ciegas con Gold 200 real, microscopio)
- Estudio anterior: https://claude.ai/artifact/1UroqoYAyzv5GUMGmUSE49
- Lo que pidió, y en lo que se quedó corto el motor 3 ("parece un simple filtro"): que se simule TODO, cámara, película grano a grano, revelado y escáner, y que al ver la foto uno piense "¿con qué cámara la han hecho?".
- Pidió ver las pruebas ANTES de la app. Antes de la app: enseñarle las pantallas.
- C-41 es solo la idea que le llamó la atención, no el modelo a copiar. La referencia es la película real. No subir aquí sus capturas.
- No usar el navegador en la nube si se puede evitar: pide permiso en cada paso.

## La app (`carrete/app/`)
Idea del usuario: elegir carrete y número de fotos, ver al disparar una prueba que no es la calidad final, y que al acabar se revele entero tardando lo que haga falta.

- **Pantallas** (SwiftUI, iOS 17): cámara (ventanilla con el carrete puesto y lo que queda, exposición, flash, prueba rápida 2 s tras disparar), poner carrete (13 películas; compacta, réflex o desechable; 6, 12, 24 o 36), carretes, tira de negativos mientras revela, copias, y foto en grande con «Mantén: digital».
- **`Motor/`**: el motor 4 en C++ (`motor.cpp`, `base.hpp`), sin librerías. Contra el de Python, sin azar: diferencia de color media 0,2-0,5 en las 13 películas; el grano mide lo mismo. Los números de cada película, en `Resources/peliculas.bin` (los saca `pruebas/exporta.py`). Si se toca el motor en Python: volver a exportar y pasar `pruebas/compara.py`.
- **Disparo** (`Visor.swift`): gran angular. RAW Bayer de una sola toma y a media exposición (para no quemar luces); con la réflex, ProRAW de 48 MP, porque el 50 mm solo usa la mitad del encuadre. Si el RAW falla, foto normal. La luz de la escena sale de los datos de la foto; la distancia enfocada, de las notas del iPhone.
- **Revelado** (`Revelado.swift`): original → luz lineal (`CIRAWFilter` sin curva) → distancias (Depth Anything V2 Small de Apple, lo baja GitHub al compilar) → motor. Foto a foto; si se sale de la app, sigue por donde iba. En segundo plano no empieza fotos: iOS no deja usar la gráfica.
- **GitHub** (`.github/workflows/carrete.yml`): cada cambio en `carrete/app/` compila, revela un carrete en un iPhone simulado (`pruebas/simulador.sh`), publica el IPA y deja capturas y registro en la rama `carrete-pruebas`. Con «[solo prueba]» en el mensaje no publica.
- **Sin comprobar** (el simulador no tiene cámara): disparo RAW, flash, enfoque al tocar, foto tumbada, distancias reales, tiempo y calor en el iPhone. En el simulado, 50-85 s por foto.
- Un JPG ya retocado sale más duro que un RAW (pasaba igual en Python).

## Motor 4 (`carrete/motor4/`, usa también lo de `motor3/`)
1. **`escenas.py`**: la luz de partida. RAW tal cual. A la foto de móvil se le deshace antes el HDR (mapa de ganancia) y la nitidez (`desmovil`).
2. **`prof.py`**: distancia de cada punto (Depth Anything V2 Small, ONNX de `fabio-sim/Depth-Anything-ONNX`). En el iPhone, la suya.
3. **`camara.py`**: réflex 50 mm, compacta 35 mm y desechable 30 mm. Diafragma y tiempo según la luz real de la escena (EV), error del fotómetro, enfoque y círculo de confusión por distancia, pulso, esquinas blandas, astigmatismo, bordes de color, barril, reflejos (solo lámparas y sol), velo y viñeteo.
4. **`emulsion.py` + `cristales.c`**: cada capa son hasta 5 emulsiones, de rápidas a lentas, elegidas para que la curva publicada SALGA de los cristales. Cada cristal tiene sitio, tamaño y umbral (4 fotones), se revela o no, y deja su mancha de tinte. Unos 8 millones por mm² y capa: 14-32 mil millones por foto en color, unos 3 mil millones en blanco y negro. `lupa()` dibuja esos mismos cristales uno a uno. Compilar: `gcc -O3 -march=native -ffast-math -fopenmp -shared -fPIC cristales.c -o cristales.so -lm`.
5. **`laboratorio.py`**: `negativo` (frenos entre capas, revelado desigual), `polvo`, `noritsu` (contraste y curva sacados de escaneos Noritsu reales; aclara sombras grandes y sujeta cielos), `escanea` (3130 px, algo torcido y recortado, nitidez de laboratorio).
6. **`analogica.py`** lo junta (`toma(foto, camara, pelicula)`); `rueda.py` hace las fotos a tamaño final, `vista.py` una hoja rápida, `ciegas.py` las parejas, `micro.py` el microscopio, `monta4.py` + `pagina.html` la página.

Tarda 60-85 s por foto con 2 núcleos y sin GPU (el de C++, 40-46 s). En el iPhone, sin medir.

### Medido
- Grano contra los negativos de Gold 200: el espectro queda a 1,2 dB o menos en girasoles y gladiolo. En las calabazas el simulado sale 2-5 dB más nítido en lo fino: su foto real está algo más blanda.
- Tri-X: RMS 17 a densidad 1, el dato de Kodak. HP5, con el mismo factor.
- El color de cada pareja a ciegas usa el ajuste que no vio esa escena. La cantidad de grano y el escáner se ajustaron mirando las tres.
- A ojo: parámetros de las tres cámaras, `BASE` de Superia, corrección de luz de bombilla, `kodak800` (sin hoja publicada: UltraMax con grano de 800).

### Lo que no puede
El flash donde no lo hubo; el desenfoque falla a veces en pelo y bordes finos; los JPG ya retocados quedan peor que los RAW.

## Motor 3 (`carrete/motor3/`)
1. **`pelis.py`**: de la hoja publicada de cada película saca lo que ve cada capa. Términos `r g b √rg √gb √rb`: no cambian con la exposición. Esto arregló el rojo naranja: la capa roja no se puede imitar con una matriz 3×3.
2. **`ajuste2.py`**: Gold 200 partiendo de esos datos. Casi sin tocar los números predice MEJOR las escenas no vistas (0,0575 de densidad) que el ajuste libre de antes (0,062); por eso las demás películas se pueden hacer solo con datos publicados.
3. **`motor3.py`**: limpia el ruido del sensor (`limpia`), luz que se extiende en la emulsión (15 % a 60 µm), halo rojo, curvas, influencia entre capas, grano contado. `INFO` tiene los números de cada película.
4. **`escaner3.py`**: el mismo escáner para todos los negativos. Coloca los medios, no quema las luces, quita solo parte del tinte (`lab`), y con poca o mucha luz deja el tinte de cada película (`RARO`). Las diapositivas pasan por el espectro real de sus tintes (`lutdia`, `eje`).

12 películas: Gold 200, Portra 400, UltraMax 400, Ektar 100, Superia 400, Fujifilm 400, CineStill 800T, Tri-X 400, HP5 Plus, Kodachrome 64, Velvia 50, Ektachrome E100.

## Cuánto se parece
- Gold 200 real, 3 escenas, igualando brillo y tinte: antes 4,9, ahora **4,2**. Sin igualar: 5,8 y 5,4. Mejoran verdes (6,3 → 4,1) y naranjas (5,1 → 4,1), algo los azules (7,4 → 7,0); los rojos igual de media; **los morados empeoran (4,0 → 6,2)**. El color se probó con escenas no vistas, pero el contraste del escáner se eligió mirando las tres.
- Portra 400 y UltraMax reales con carta de color (muestras libres de https://www.analog.cafe/app/film-compare; no subirlas aquí): Portra 6,1 frente a 8,3 de la foto digital; UltraMax 7,5 frente a 9,2. Lo que más falla: naranja y verde agua.
- Las otras 9, solo con datos publicados. Sin contrastar con fotos reales.
- Grano de Gold: cantidad y forma como en los negativos. El de las demás, por su granularidad conocida y a ojo.
- A ojo: `RARO` (dirección según Dehancer), `BASE`, la fuerza del halo de CineStill.

## Falta
- Noche de verdad en RAW, ProRAW y Bayer del iPhone del usuario, tiempo en el teléfono.
- Los programas usan `/home/claude/est` y `/home/claude/ext`. Orden: primero `film.py real.py dig.py corr.py datos_lisas.py mano.py ajuste.py nori.py grano_mide.py grano_fit.py comp2.py` de `carrete/estudio/`, luego `ajuste2.py luzmide.py prueba1.py medida3.py carta3.py tanda.py 0|1 extra.py`.
- Película real: https://github.com/DhaliwalX/gold200-dataset (el ZIP de 555 MB está en Releases). Datos: https://github.com/DhaliwalX/fotufilm-engine (perfiles CC BY-SA 4.0: citar a Fotufilm y MUAStudio Inc.).
- RAW: `immich-app/test-assets`, `lclevy/canon_cr3`. JPG libres: `tools/looks/fotos_reales.py`.

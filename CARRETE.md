# Carrete — estado

Cámara de película virtual. Va aparte de Editor 2, en la rama `carrete`, hasta que el usuario diga de juntarla.

**Ahora (24-12-2026):** paso 2, repaso del revelado y películas nuevas, hecho. **No hay nada de la app.** Se espera a que el usuario vea las pruebas y diga qué películas se quedan y si el revelado le convence.

- Pruebas nuevas (privadas): https://claude.ai/artifact/2Jbi9qzZhuii793d2zUHeP
- Estudio anterior: https://claude.ai/artifact/1UroqoYAyzv5GUMGmUSE49
- Pidió ver las pruebas ANTES de la app. Antes de la app: enseñarle las pantallas.
- C-41 es solo la idea que le llamó la atención, no el modelo a copiar. La referencia es la película real. No subir aquí sus capturas.
- No usar el navegador en la nube si se puede evitar: pide permiso en cada paso.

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

## Lo siguiente, si le convence
App aparte (nombre e identificador propios, gratis, IPA desde GitHub): pantallas primero, luego cámara RAW, carrete puesto, acceso directo y guardado en Fotos. En un chat nuevo.

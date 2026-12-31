# Carrete — estado

Cámara de película virtual. Va aparte de Editor 2, en la rama `carrete`, hasta que el usuario diga de juntarla.

**Ahora (31-12-2026): la 0.8**, con tres carretes de grano gordo que pidió y un repaso de fallos. Se espera a que la pruebe, y también lo de la 0.7. Lo que cambia, más abajo.

**NORMA (la dio él, enfadado):** no tocar la app ni subir ni publicar una versión nueva sin que lo confirme. Mientras pregunta o comenta, seguir hablando.

**Otra norma (31-12-2026):** «si se pasaba no esperes a que yo lo vea, compruébalo antes». Cualquier look, medido contra fotos reales antes de enseñarlo (`carrete/motor10/LEEME.md`).

- IPA (enlace fijo): https://github.com/Pillopips/app-2-nativa/releases/download/carrete-latest/Carrete.ipa (se instala con Sideloadly; es otra app: `com.pillopips.carrete`)
- Pruebas (privadas): https://claude.ai/artifact/2Jbi9qzZhuii793d2zUHeP (14 fotos en grande, prueba a ciegas con Gold 200 real, microscopio)
- Estudio anterior: https://claude.ai/artifact/1UroqoYAyzv5GUMGmUSE49
- Lo que pidió, y en lo que se quedó corto el motor 3 ("parece un simple filtro"): que se simule TODO, cámara, película grano a grano, revelado y escáner, y que al ver la foto uno piense "¿con qué cámara la han hecho?".
- Pidió ver las pruebas ANTES de la app. Antes de la app: enseñarle las pantallas.
- C-41 es solo la idea que le llamó la atención, no el modelo a copiar. La referencia es la película real. No subir aquí sus capturas.
- No usar el navegador en la nube si se puede evitar: pide permiso en cada paso.

## Estudio de cámaras míticas y carretes (27-12-2026), sin añadir nada a la app
- Lo pidió: «solo estúdialos a fondo y deja la simulación lista por si hay que añadirla». Está en la rama **`carrete-camaras`**, carpeta `carrete/estudio6/` (`LEEME.md` explica todo y cómo meterlo). **Preguntarle qué quiere antes de añadir.**
- Cámaras listas: Fuji QuickSnap, Olympus mju II, Olympus Pen EE, Yashica T2, y además Olympus XA2, Nikon L35AF, Konica C35 y Ricoh GR1. El objetivo se calcula rayo a rayo con recetas de patentes.
- 27 carretes más revelados y comparados con los 13 de la app.

## Pendiente
- El desenfoque más abierto de la réflex, la Phoenix y cambiar la Superia: probados y descartados por él. No volver a proponerlos.
- **Flash:** el arreglo solo se ha probado con flash simulado. Hay que verlo en su iPhone.
- Para leer una prueba suya: `exiftool` sobre el archivo (el comentario lleva versión, enfoque, distancias, luz, flash, redondo y reflejos).

## La 0.8 (31-12-2026)
Medidas y cómo se hizo: `carrete/motor10/LEEME.md`. Lista de 15 carretes.
- **Kodak Ektachrome P1600** (suave), **ScotchChrome 1000** y **Kodak Recording 2475** (blanco y negro). Las dos primeras, diapositivas: sin papel ni hoja. La 2475 lleva los papeles Ilford, negativo y hoja, y es más gris y blanda que en la página que vio: las fotos reales son así.
- **Fallos arreglados:** (1) tocar dos veces «Guardar» en una foto, o en la hoja, la metía dos veces en Fotos: ahora se guarda de una en una y se mira cómo está (`Guardar.enFila`). (2) Si `rollos.json` no se entendía, la app empezaba de cero y escribía encima, perdiendo la lista: ahora se aparta una copia (`rollos-dañada.json`) y se salvan los carretes legibles. (3) Disparar con la cámara aún abriéndose no hacía foto y no decía nada: ahora avisa.
- **Prueba nueva**, modo `grano` en `simulador.sh`: revela de verdad los tres, con papeles, negativo y hoja.
- **No la pidió:** Agfachrome 1000 y medio fotograma. No meterlos sin que lo diga.

## La 0.7 (31-12-2026)
Sale de su lista del 31-12-2026. No tocar lo que dijo que le gusta: la hoja, Kodachrome 64 y desechable + Kodak 800 + flash.
- **Papeles al momento** (`CuartoOscuro.yaMismo`, `papelRapido`): tardaban porque hacían cola con los negativos y la hoja y competían con el revelado. Ahora tienen su cola, el revelado se aparta (`Turno`) y se ve una prueba a 1200 puntos mientras entra la copia. En el iPhone simulado, 0,3 s la prueba y 1,3 s la copia. Se puede tocar otro papel sin esperar: manda el último.
- **Negativos en grande** (`PantallaTiras.swift`): la película de borde a borde, un fotograma por pantalla, se pasa con el dedo; debajo, «Mantén: positivo», «Abrir la foto» y un índice. La lupa ya no está.
- **Original a mano**: botón «Original» en la foto (foto normal o RAW), y «Guardar las originales en Fotos» en el menú del carrete. No cambia lo que haya en Opciones.
- **Álbum en Fotos** (`Albumes`): de serie, uno para todo, «Carrete»; en Opciones, uno por carrete (en una carpeta «Carrete») o ninguno. iOS pide **acceso completo**; si no se da, se guarda igual sin álbum. Las originales no van al álbum. Lo guardado antes no se mueve.
- **Kodak 800** vuelve a la lista (12 carretes) y el texto de Velvia ya no dice «perdona poco».
- Pruebas: `testAlbum` pulsa «Permitir acceso total» de verdad (`simctl privacy grant photos` no basta en iOS 26). «[album]» en el mensaje prueba solo lo de Fotos, en unos 15 minutos.
- **Sin comprobar** (necesita su iPhone): cuánto tardan ahí los papeles, además de lo pendiente de la 0.6.

## La 0.6 (30-12-2026)
Motor y pruebas: `carrete/motor8/LEEME.md`. Página con las maquetas que aprobó: https://claude.ai/artifact/Rn6r7AormCPybhgg1KViJt
- **El carrete en el visor** (`VisorVivo.swift`, `visor.hpp`), en Opciones y apagado de serie. Va encima del visor de siempre: si algo falla, se ve el de debajo. Cuatro veces por segundo se revela un fotograma de 180 puntos y sale una tabla de color y un mapa de luz; la gráfica los aplica a cada imagen.
  - Se afina solo (`Afinado`): el fotograma del disparo contra la luz del RAW. Se guarda en el teléfono, una medida por lente, y se puede borrar en Opciones. **Hay que verlo en su iPhone**: aquí se midió con la foto de Apple, no con vídeo.
- **Papel** (`papel.hpp`, `Negativo.swift`): Kodak Portra, Fuji Crystal, Kodak Premier y Kodak 2393; en blanco y negro, Ilford suave, normal y duro. Se elige debajo de la foto. La copia sin papel no se toca nunca. A Fotos van las dos (se cambia en Opciones). En diapositivas no sale.
- **Carrete terminado** (`PantallaTiras.swift`): solo copias o completo (copias, negativos con lupa y hoja), en Opciones. En diapositivas, tiras en positivo y sin hoja.
- Al revelar se guarda el negativo (`tintes.jpg`, 1 MB). Los carretes de antes no lo tienen: se saca de la copia.
- **Luz de +2 a −2 al revelar** (`Foto.luz`): en la foto, con prueba rápida, y luego se hace la copia. Necesita la original.
- **Revelar fotos de la galería** sin gastar carrete (`PantallaSuelta.swift`): salen en «Fotos sueltas» (`Rollo.suelto`).
- **Lista de 11**, con LomoChrome Purple y Turquoise al final. HP5, Kodak 800 y Ektachrome, retiradas: sus carretes se siguen abriendo.
- **Velvia** ya no se quema ni pierde los rosas (filtro degradado y tinte propio).
- **Créditos** en Opciones: obligatorios por la licencia CC BY-SA 4.0. No quitarlos.
- **Un cierre sin explicar del todo:** en el iPhone simulado, la app se cerró una vez al revelar fotos sueltas (commit ab52887, Xcode 26.3). En el informe no sale nada de la app: es código de Apple, y parece del vigilante de hilos que Xcode añade en las pruebas. Repetido 22 veces (Xcode 26.6), ninguna. Si le pasa en su iPhone, mirar primero ahí. Para repetir una prueba: «[solo prueba] [repite testSuelta]» en el mensaje.
- Publicada desde ab52887. Lo de después son solo pruebas y notas.
- **Sin comprobar** (necesita su iPhone): el visor con la cámara de verdad, cuánto calienta, y lo que quedaba de la 0.5 (flash, 0,5, x3 y fotos seguidas).

## La 0.5 (28-12-2026)
Salió de 28 fotos suyas y de sus comentarios carrete a carrete. Su favorito es el Tri-X: **no tocar Tri-X ni HP5**.
- **Revelado corregido** en los 10 de color: blancos quemados, velo con poca luz, cielos morados, interiores muy naranjas. Todo en `carrete/motor7/LEEME.md`, con el control automático. Pidió hacerlo bien y no a ojo con cuatro fotos: antes de enseñar un cambio de revelado, pasar las 52 escenas y `control2.py`.
- **Fuera el Fujifilm 400**: llevaba los mismos números que el UltraMax. Sigue en `Pelicula.retiradas` y en `peliculas.bin` para que se abran sus carretes viejos.
- **Zoom** con botones 0,5 / 1 / 2 (13, 24 y 48 mm) y los milímetros debajo; pellizcando, hasta 70 mm. La compacta se abre a 24 y la réflex a 48. El **x3 del iPhone viene apagado** (a él le falla a veces) y se activa en Opciones: botón 77 y hasta 105 mm, 135 en la réflex.
- **El 0,5 no es una cámara aparte** (lo dijo claro): es un punto más del zoom, normal o con el botón «Redondo» (ojo de pez en círculo, `carrete_pez` y `carrete_marco`; cámara `pez` en el motor). En redondo se usa el 4:3 entero, sin distancias.
- **Reflejos** (los círculos de luz) a poco más de la mitad de antes, y en la foto ya revelada, «Quitar los reflejos»: la misma foto, con los mismos cristales, sin ellos. Solo sale si se notan (`Foto.reflejos` > 0,05). La copia vieja se queda hasta que sale la nueva (`Foto.rehacer`, `Foto.vez`).
- **Guardar la original** a la vez que la copia: foto normal (de serie), RAW o no. `Guardar.original`.
- **Flash**: no se fuerza el blanco del sol y `carrete_flash` separa por distancias su luz de la del sitio.
- **Fotos ya hechas** (HEIC, JPG): `carrete_deshaz` con su mapa de luces, si lo trae, en lugar de `carrete_desmovil`.
- **Opciones**: rueda dentada en Carretes.
- **Disparar seguido** sin esperar a la prueba, que se asoma en pequeño.
- **Sin comprobar** (el simulador no tiene cámara): el paso al 0,5 y al x3 de verdad, su distorsión en el RAW, la ráfaga real y el flash.

## La 0.4 (26-12-2026): en la réflex, pellizcar da lo mismo que tocar el número
- En la 0.3, pellizcar en la réflex ponía un zoom 35-135 f/3,5-4,5, con menos luz y menos fondo borroso que los números. Era fiel a una cámara real, pero al usuario le pareció contraproducente, y con razón: a 84 y a 85 mm salían fotos distintas sin saber por qué. **No volver a ponerlo.**
- Ahora el objetivo cambia poco a poco con la focal: f/1,8 hasta 50 mm, f/2 a 85 y f/2,8 a 135 (`camara` en `motor.cpp`). Comprobado que no hay saltos entre focales vecinas (`motor5/zoom3.py`). Los números hacen el zoom suave, igual que en la compacta.
- Con buena luz la réflex cierra a f/4 o f/5,6 aunque haya alguien cerca; solo abre del todo con poca luz. Se le ha ofrecido abrir más en los retratos de día; pendiente de lo que diga.

## La 0.3 (25-12-2026): zoom variable, paisajes y versión a la vista
- **Zoom a cualquier milímetro** (lo pidió: «zoom variable, ¿eso jode mucho la simulación?»; no: el motor calcula diafragma, tiempo, profundidad y nitidez para cualquier focal). Pellizcando en cualquier sitio menos sobre el disparador, o arrastrando el dedo por los botones.
- Mientras se mueve el dedo no se salta al tele del iPhone, porque corta la imagen un momento: se salta al soltar, con un parpadeo (`Objetivo.pon`, `cambiando`).
- **Paisajes** (preguntó: «¿y si hago un paisaje?»). Había un fallo: la distancia salía del dato 12 de las notas de Apple, y a un valle le pone 25 cm, así que podían salir borrosos. Con 54 fotos de iPhone (`motor5/hojaip.py`) se vio que vale la medida del enfoque (dato 56, en cm, si el 61 no es 0) y, si falta, la posición del objetivo (dato 47): `Distancias.delIPhone`. Se lee del original al revelar, así que «Revelar otra vez» también arregla las fotos viejas.
- Orden para la distancia: cara → tamaño de la persona → lo que midió el iPhone → lejos. Si no se sabe nada, todo nítido.
- Con el foco lejos, el programa cierra a f/8 si hay luz. Medido en cuatro paisajes: nitidez 100 % con la compacta, la réflex de 50 y la de 85 (antes, hasta un 69 % menos).
- La ficha de cada foto dice a qué distancia enfocó y con qué versión se reveló. La versión sale arriba en «Carretes», leída de la app. **Subir los dos números de `project.yml` en cada versión.**
- `PruebasUI/Zoom.swift`: dedos de verdad en el iPhone simulado (pellizcar, arrastrar y tocar).

## La app (`carrete/app/`)
Idea del usuario: elegir carrete y número de fotos, ver al disparar una prueba que no es la calidad final, y que al acabar se revele entero tardando lo que haga falta.

- **Pantallas** (SwiftUI, iOS 17): cámara (ventanilla con el carrete puesto y lo que queda, exposición, flash, prueba rápida 2 s tras disparar), poner carrete (13 películas; compacta, réflex o desechable; 6, 12, 24 o 36), carretes, tira de negativos mientras revela, copias, y foto en grande con «Mantén: digital».
- **`Motor/`**: el motor 4 en C++ (`motor.cpp`, `base.hpp`), sin librerías. Contra el de Python, sin azar: diferencia de color media 0,2-0,5 en las 13 películas; el grano mide lo mismo. Los números de cada película, en `Resources/peliculas.bin` (los saca `pruebas/exporta.py`). Si se toca el motor en Python: volver a exportar y pasar `pruebas/compara.py`.
- **Disparo** (`Visor.swift`): gran angular o tele, según la focal. ProRAW si el iPhone lo tiene; si no, RAW Bayer de una sola toma y a media exposición (para no quemar luces). Si el RAW falla, foto normal. La luz de la escena sale de los datos de la foto; la distancia, de la cara o, si no hay, de la medida de enfoque del iPhone.
- **Revelado** (`Revelado.swift`): original → luz lineal (`CIRAWFilter` sin curva) → distancias (Depth Anything V2 Small de Apple, lo baja GitHub al compilar) → motor. Foto a foto; si se sale de la app, sigue por donde iba. En segundo plano no empieza fotos: iOS no deja usar la gráfica.
- **GitHub** (`.github/workflows/carrete.yml`): cada cambio en `carrete/app/` compila, revela un carrete en un iPhone simulado (`pruebas/simulador.sh`), publica el IPA y deja capturas y registro en la rama `carrete-pruebas`. Con «[solo prueba]» en el mensaje no publica. Desde la 0.6, tampoco si alguna prueba de `PruebasUI` falla.
- **Sin comprobar** (el simulador no tiene cámara): el recorte de personas (en el simulador sale vacío; si falla, se enfoca a la cara), ProRAW a 12 y 48 MP, cambio al tele, pellizco, flash. En el iPhone 14 Pro la 0.1 tardaba 20-28 s por foto; en el simulado, 60-90 s.
- Un JPG ya retocado sale más duro que un RAW (pasaba igual en Python).

## La 0.2: qué fallaba y qué se cambió (`carrete/motor5/`, con su LEEME)
- **Desenfoque**: la réflex enfocaba al centro (la cortina, no la persona) y la compacta tenía error de enfoque a propósito. Ahora se busca a la persona (Vision: caras y recorte), su distancia sale del tamaño de la cara, dentro de una persona casi no hay diferencia de foco y el desenfoque tiene tope. Además, si se tocaba para enfocar, el iPhone se quedaba clavado a esa distancia en las fotos siguientes (`sueltaFoco`). La compacta ya no falla ni en foco ni en luz: le quedan grano, esquinas blandas, reflejos y motas.
- **Quemado**: (1) el motor daba por recortado el trozo más claro de cualquier cielo y lo reventaba a parches blancos; ahora solo si los puntos se amontonan en el tope del sensor (`luces`). (2) La copia se aclaraba sin mirar la cara; ahora manda la cara, y las sombras se abren aparte (`noritsu`).
- **Color**: los frenos entre capas estaban a un cuarto de lo real. Se ajustaron con negativos de verdad y se probó en fotos no vistas (error en densidad): Gold 0,041 → 0,036; Portra 0,041 → 0,024; UltraMax 0,037 → 0,033; CineStill 0,057 → 0,039. Lo que ve cada capa sale ahora del espectro de cada color, no de una matriz.
- **Blanco**: con «5500 grados, tinte 0» de Apple faltan 10 puntos de tinte y todo RAW salía algo verdoso. Ahora se pone el color exacto de la luz de día (`Luz.blanco`, comprobado en el iPhone simulado).
- **Escáner** contra copias Noritsu reales del mismo negativo: Portra 400 casi igual en tono y color; Fujifilm 400 salía magenta y ahora usa la física de UltraMax (se fabrican en EE. UU.; que sean la misma película es lo que dice la gente, no Fuji).
- **iPhone 14 Pro**: su RAW se llena al 86 %. El HEIC trae unas 1,2 veces más contraste y 1,5 más color que la luz real (medido en una sola escena); se deshace en `carrete_desmovil`.
- **ProRAW** en los Pro (varias tomas, más margen): 12 MP, y 48 MP cuando se recorta mucho (desde unos 43 mm sin tele). Pesan: unos 25 y 75 MB por foto; se pueden borrar los originales desde el menú del carrete.
- **Zoom**: compacta de 35 a 105 mm seguido (botones o pellizco), y al alargarlo pierde luz como las de verdad (f/3,5 → f/9,4). Réflex con objetivos de 35, 50, 85 y 135 mm. La desechable, fija. A partir de 77 mm entra el tele del iPhone.
- `Foto.focal` y `Foto.toque` son optativos para que se sigan abriendo los carretes de la 0.1.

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

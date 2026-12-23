# Editor 2 — lista de pendientes

Al día el 23-12-2026, con la 0.41. Orden decidido por el usuario: primero las Mejoras; los fallos y filtros de siempre van al baúl de secundarias.

Los detalles técnicos están en `ESTADO.md`. Hay un documento más largo, `claude/PENDIENTES.md`, en los archivos del proyecto de Claude (no en GitHub): puede tener algún detalle que falte aquí.

## Mejoras
Hechas en la 0.38 (falta verlas en el iPhone):
- Galería 3x3 como el Estudio de VSCO y selección que se nota en fotos con borde.
- Colores vivos del iPhone (P3).
- Pestaña «Más usados» y estrella de favoritos a la vista.

Cerrado sin cambios:
- Grano: comparado con exportaciones de VSCO (intensidad 5 y 12) y coincide, también en lo oscuro. Los niveles «VSCO» suben intensidad y tamaño a propósito.

Aprobadas por el usuario el 23-12-2026 (hechas en la 0.39; falta verlas en el iPhone):
- **Dream y Dream · sujeto nítido se quedan como están**, los primeros de la lista (dicho por el usuario). **Dream 2**: look nuevo aparte, sacado de sus 14 imágenes de ejemplo; se quedan los dos. Las pruebas B y C se descartan.
- **Ruido y desenfoque ajustables** en Dream e Impreso (los dos hasta 0).
- **Quitar de la lista los 11 Dream antiguos** (Autopista, Neón, Brasas…). Los tres Impreso 70 se quedan. Las fotos que ya los llevan no cambian.
- **Impreso arcoíris:** que la luna, las estrellas y las nubes se vean aunque esté al máximo.
- **Estudio:** dos toques en una foto abren el editor; al guardar o compartir, una o varias, elegir también formato y calidad.
- **Importar:** ver las fotos enteras, no en cuadrados.
- **Capas**, muy sencillas y con el diseño de la app: otro filtro o efecto, otra foto, fuga de luz o polvo encima, con opacidad y mezcla. La doble exposición se queda como está.
- **Looks de cámara:** no quitarlos; estudiarlos otra vez y mejorarlos.
- **RAW:** probados 29 de iPhone, Canon, Nikon, Sony, Fuji, Olympus, Panasonic, Ricoh, Leica, Pentax, DJI, Samsung y Google. Arreglado: Nikon, Sony y Ricoh se abrían como miniatura o no se abrían.
- **Limpieza general.**

Sin hacer nada más:
- Curvas HDR: ya se compararon sin filtro, P5 y F2. No hace falta que el usuario mande nada.

## Por comprobar en el iPhone
- 0.41: el marco de Ajustar contra los bordes, una luna en HDR en la app frente a Fotos, y cuánto pesa una foto en Máxima.
- 0.40: pintar un cielo con el pincel sin levantar el dedo (que vaya fluido y no deje franjas) y el pelo en Impreso rosa y arcoíris.
- 0.39: dos toques en el Estudio, importar viendo las fotos enteras, mover una capa de foto con el dedo, guardar varias a la vez y capas en fotos de 48 MP.
- 0.38: la galería con muchas fotos (que vaya fluida), las miniaturas antiguas (se rehacen solas la primera vez) y los colores vivos en pantalla y al exportar en SDR y en HDR.
- Impreso en atardeceres, fondos lisos y de noche, con las 7 paletas.
- Silueta a 50 y 100, y las paletas de Dream.
- HDR con Dream: si brilla bien o demasiado, y cuánto pesa la foto en Media, Alta y Máxima.
- Si el grano se mantiene al cambiar de filtro.

## Funciones grandes
- **Android y PC:** primera versión publicada (0.1). Los detalles están en `ESTADO.md`. Falta, por orden:
  1. Probarla en el Redmi y en el PC del usuario (Más → Medir la velocidad).
  2. Sujeto nítido y Silueta (buscar a la persona sin Vision) y el cielo de Impreso rosa y arcoíris (`SkyFinder`).
  3. Capas, Doble exposición y Pincel.
  4. HDR (JPG «Ultra HDR») y RAW.
  5. Texto en los marcos Escáner y Tira 35 mm, historial, elegir varias fotos para guardar, organizar herramientas.
  6. En PC: aprovechar mejor la columna de la derecha.
- **Luna (propuesto por el usuario, con prototipo; falta su visto bueno para meterlo en la app):** `tools/procesador/luna.py`. Encuentra sola la luna (un disco claro con relieve sobre cielo liso) y, antes del filtro, la baja lo justo para que ESE filtro no la aclare más que la foto ni le borre los mares. Medido con los 216 filtros en una foto real: los que la aclaran de más pasan de 41 a 0; los que le quitan más de la mitad del relieve, de 59 a 1. Fuera de la luna no cambia nada, y no salta con nubes, cascadas, nieve, espuma ni farolas. No actúa con eclipses, lunas crecientes, lunas quemadas del todo ni muy pequeñas (menos de un 0,75 % del lado largo de radio).
- Vídeo: no. El usuario ya tiene otra app para eso.

## Baúl de secundarias
### Fallos
- Dream Original: cerco verde cuando el cielo pasa de amarillo a azul. No se toca: el usuario quiere ese look como está.
- Impreso: entre las ramas de un árbol muy tupido el cielo se queda sin pintar.

Arreglados en la 0.40: pincel en cielos (franjas de luz), pared pegada entre los pelos, postes finos, grano basto al ampliar, silueta en fotos casi negras (en Dream 2) y, vistos al probar, el cielo pintado sobre el agua y las nubes y cables tomados por lunas.

### Filtros
- KP5, KP7 y KU1 dan un salto al mover Carácter. Hace falta la carta de VSCO con KP5 en Carácter 0 y +3.
- Revisar FA1, KA3X, Carácter + Calidez e Intensidad 3/6.

## Aparcado
- Quitar datos internos que no se usan (2,8 MB menos): el usuario no lo quiere si hay riesgo de que vaya peor, y la app ya ocupa poco. Se deja como está.
- Pincel para corregir el sujeto: al usuario le parecía complicar las cosas.

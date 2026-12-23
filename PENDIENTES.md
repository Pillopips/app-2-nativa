# Editor 2 — lista de pendientes

Al día el 23-12-2026, con la 0.38. Orden decidido por el usuario: primero las Mejoras; los fallos y filtros de siempre van al baúl de secundarias.

Los detalles técnicos están en `ESTADO.md`. Hay un documento más largo, `claude/PENDIENTES.md`, en los archivos del proyecto de Claude (no en GitHub): puede tener algún detalle que falte aquí.

## Mejoras
Hechas en la 0.38 (falta verlas en el iPhone):
- Galería 3x3 como el Estudio de VSCO y selección que se nota en fotos con borde.
- Colores vivos del iPhone (P3).
- Pestaña «Más usados» y estrella de favoritos a la vista.

Cerrado sin cambios:
- Grano: comparado con exportaciones de VSCO (intensidad 5 y 12) y coincide, también en lo oscuro. Los niveles «VSCO» suben intensidad y tamaño a propósito.

Aprobadas por el usuario el 23-12-2026 (son la 0.39, en pruebas en la rama `dev`):
- **Dream y Dream · sujeto nítido se quedan como están**, los primeros de la lista (dicho por el usuario). **Dream 2**: look nuevo aparte, sacado de sus 14 imágenes de ejemplo; falta que diga si lo quiere. Las pruebas B y C se descartan.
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
- 0.38: la galería con muchas fotos (que vaya fluida), las miniaturas antiguas (se rehacen solas la primera vez) y los colores vivos en pantalla y al exportar en SDR y en HDR.
- Impreso en atardeceres, fondos lisos y de noche, con las 7 paletas.
- Silueta a 50 y 100, y las paletas de Dream.
- HDR con Dream: si brilla bien o demasiado, y cuánto pesa la foto en Media, Alta y Máxima.
- Si el grano se mantiene al cambiar de filtro.

## Funciones grandes
- Android y PC.
- Vídeo: no. El usuario ya tiene otra app para eso.

## Baúl de secundarias
### Fallos
- Pelo suelto en Impreso: se queda la pared pegada entre los pelos.
- Autopista a 100: franjas en la cara.
- Silueta a 100: se pierde en fotos casi negras.
- Postes finos: casi desaparecen con mucho desenfoque.
- Dream Original: cerco verde cuando el cielo pasa de amarillo a azul.
- Impreso: grano basto al ampliar mucho.
- Pincel en cielos y franjas de luz.

### Filtros
- KP5, KP7 y KU1 dan un salto al mover Carácter. Hace falta la carta de VSCO con KP5 en Carácter 0 y +3.
- Revisar FA1, KA3X, Carácter + Calidez e Intensidad 3/6.

### Grano (visto al probarlos todos)
- Dream «Fino» mide casi como el VSCO 3; entre Fino, Medio y Grueso el tamaño solo cambia un 10 %.
- Dream e Impreso nuevos: el grano va con el ancho de la foto y sale un 33 % más grande en horizontal que en vertical.
- «Cámara desechable» y «35 mm ISO 800» son casi iguales; «Sensor digital» dice «más en sombras» y no lo cumple.

## Aparcado
- Quitar datos internos que no se usan (2,8 MB menos): el usuario no lo quiere si hay riesgo de que vaya peor, y la app ya ocupa poco. Se deja como está.
- Pincel para corregir el sujeto: al usuario le parecía complicar las cosas.

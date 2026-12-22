# Editor 2 — lista de pendientes

Al día el 22-12-2026, con la 0.38. Orden decidido por el usuario: primero las Mejoras; los fallos y filtros de siempre van al baúl de secundarias.

Los detalles técnicos están en `ESTADO.md`. Hay un documento más largo, `claude/PENDIENTES.md`, en los archivos del proyecto de Claude (no en GitHub): puede tener algún detalle que falte aquí.

## Mejoras
Hechas en la 0.38 (falta verlas en el iPhone):
- Galería 3x3 como el Estudio de VSCO y selección que se nota en fotos con borde.
- Colores vivos del iPhone (P3).
- Pestaña «Más usados» y estrella de favoritos a la vista.

Cerrado sin cambios:
- Grano: comparado con exportaciones de VSCO (intensidad 5 y 12) y coincide, también en lo oscuro. Los niveles «VSCO» suben intensidad y tamaño a propósito.

Pedidas por el usuario (solo apuntadas, sin empezar; esperar su visto bueno):
- Ajuste de ruido (grano) también en los filtros Dream. Ahora, en los Dream nuevos («Dream» y «Dream · sujeto nítido»), el grano del look es fijo (`grainAmt = 1` en `StyleFX.swift`): solo cambia con la intensidad del filtro, y la herramienta Grano pone otro encima.

Falta material del usuario:
- Curvas HDR: solo están medidas sin filtro, P5 y F2. Los demás filtros usan la de «sin filtro». Para cada uno hace falta la misma foto exportada de VSCO en HDR y en SDR con ese filtro.
- RAW: lo revela el motor de Apple. Hace falta un RAW que no le guste, junto a cómo querría verlo.

## Por comprobar en el iPhone
- 0.38: la galería con muchas fotos (que vaya fluida), las miniaturas antiguas (se rehacen solas la primera vez) y los colores vivos en pantalla y al exportar en SDR y en HDR.
- Impreso en atardeceres, fondos lisos y de noche, con las 7 paletas.
- Silueta a 50 y 100, y las paletas de Dream.
- Neón, Autopista y Brasas con desenfoque bajo y alto.
- HDR con Dream: si brilla bien o demasiado, y cuánto pesa la foto en Media, Alta y Máxima.
- Si el grano se mantiene al cambiar de filtro.

## Por decidir (el usuario)
- Ajuste de Dream: prueba B, C o dejarlo como está. B y C son iguales salvo el desenfoque (B un 20 % más que ahora, C un 45 %): negros grises en vez de azulados, halos más rojos, luces menos lavadas y más grano en lo oscuro; pierden rosas y violetas. El 23-12-2026 se le volvieron a enseñar comparadas con el Dream actual.

## Funciones grandes
- Capas y doble exposición.
- Looks de cámara.
- Vídeo.
- Android y PC.
- Estudio de VSCO.
- Limpieza general.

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

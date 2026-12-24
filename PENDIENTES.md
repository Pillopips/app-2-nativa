# Editor 2 — lista de pendientes

Al día el 24-12-2026, con la 0.42 de iPhone y la 0.3 de Android y PC. Orden decidido por el usuario: primero las Mejoras; los fallos y filtros de siempre van al baúl de secundarias.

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
- 0.42: fotos suyas con luna y varios filtros, también en HDR.
- 0.41: el marco de Ajustar contra los bordes, una luna en HDR en la app frente a Fotos, y cuánto pesa una foto en Máxima.
- 0.40: pintar un cielo con el pincel sin levantar el dedo (que vaya fluido y no deje franjas) y el pelo en Impreso rosa y arcoíris.
- 0.39: dos toques en el Estudio, importar viendo las fotos enteras, mover una capa de foto con el dedo, guardar varias a la vez y capas en fotos de 48 MP.
- 0.38: la galería con muchas fotos (que vaya fluida), las miniaturas antiguas (se rehacen solas la primera vez) y los colores vivos en pantalla y al exportar en SDR y en HDR.
- Impreso en atardeceres, fondos lisos y de noche, con las 7 paletas.
- Silueta a 50 y 100, y las paletas de Dream.
- HDR con Dream: si brilla bien o demasiado, y cuánto pesa la foto en Media, Alta y Máxima.
- Si el grano se mantiene al cambiar de filtro.

## Funciones grandes
- **Android y PC:** publicada la 0.3. Los detalles están en `ESTADO.md`. Falta, por orden:
  1. **Velocidad en el Redmi** (medida por el usuario el 24-12-2026, 0.3.0, Mali-G68, foto 5214 × 6952, vista 1632): colores iguales que en el iPhone (máximo 1 de 255). Sin ajustes 108 ms, AU1 101, filtro + ajustes + grano 103, Dream 309, Dream 2 246, Impreso 70 450 (la primera vez 5,3 s, busca a la persona), Impreso arcoíris 770, exportar 3,4–3,6 s. Sin ajustes tarda lo mismo que con filtro: hay unos 100 ms fijos en cada vista (unas 10 imágenes por segundo al mover un control). Falta averiguar en qué se van; primer sospechoso, sin comprobar: la vuelta de los píxeles de la gráfica (`lee8` en `gpu.rs`). Ideas: vista más pequeña mientras se arrastra el control y buscar a la persona al abrir la foto.
     **En el PC** (3070, Windows 10, medida con la 0.2.0, no la 0.3; foto 2848 × 4288, vista 2048): colores iguales (máximo 2 de 255). Sin ajustes 3 ms, AU1 3, filtro + ajustes + grano 7, Dream 30, Dream 2 65, Impreso 70 25 (la primera vez 213), exportar 0,4–0,5 s. Va sobrado: no hay nada que acelerar en el PC.
  2. ~~Sujeto nítido, Silueta e Impreso rosa y arcoíris.~~ Hecho en la 0.3.
  3. Capas, Doble exposición y Pincel.
  4. HDR (JPG «Ultra HDR») y RAW.
  5. Texto en los marcos Escáner y Tira 35 mm, historial, elegir varias fotos para guardar, organizar herramientas.
  6. **HUD nuevo de Windows, que será el del navegador en ventanas de 1000 px o más** (pedido el 24-12-2026: el actual se confunde, el scroll es raro y parece táctil). Maqueta que se puede tocar: https://claude.ai/artifact/Hmv6Po8nCDiLphBvp72CmZ — **aprobada por el usuario el 24-12-2026. Es lo siguiente que toca hacer**, antes que Capas. Copia en `tools/maqueta-windows/`: de ahí salen medidas, colores y textos.
     - Lados elegidos por el usuario: **editar a la izquierda, preajustes y looks a la derecha.**
     - Extremo izquierdo: herramientas con su nombre. A su lado, el preajuste puesto con todos sus controles a la vista (Silueta, Sujeto nítido y Paleta incluidos), y debajo Luz, Color, Detalle… plegables, con número que se puede escribir. La rueda sobre un control solo mueve el panel.
     - Centro: la foto; la rueda amplía y se arrastra para moverla.
     - Derecha: todos los preajustes en rejilla con títulos de grupo, buscador y categorías, con scroll vertical normal. Nada de scroll horizontal.
     - Estudio con carpetas propias (también pedido el 24-12-2026): crear, cambiar el nombre, quitar sin borrar las fotos, arrastrar fotos a una carpeta, «Mover a», ordenar (añadidas, fecha, nombre, editadas, por carpetas), importar una carpeta del PC. Ahora `Estudio.kt` no guarda carpetas: añadirlas a `indice.json`.
     - Por debajo de 1000 px, la distribución del móvil.
- **Luna:** hecha (0.42 de iPhone, 0.2 de Android y PC).
- **Navegador:** el editor web antiguo sigue en `web/`, parado. **Pendiente (aprobado por el usuario el 24-12-2026):** versión nueva de navegador con el mismo motor que Android y PC, para cuando esas dos estén terminadas. Sin probar todavía; ojo con la primera carga (decenas de MB) y el límite de tamaño de Safari en el iPhone.
- Vídeo: no. El usuario ya tiene otra app para eso.

## Baúl de secundarias
### Fallos
- Luna: una persona en una cafetería se tomó por luna (relieve 0,378). Bajar el límite de 0,45 a 0,35 en `Luna.swift`, `luna.rs` y `luna.py` y volver a probar las fotos con luna; en iPhone necesita versión nueva.
- Dream 2 · sujeto nítido deja la cara morada en retratos con pared amarilla (igual en iPhone).
- Dream Original: cerco verde cuando el cielo pasa de amarillo a azul. No se toca: el usuario quiere ese look como está.
- Impreso: entre las ramas de un árbol muy tupido el cielo se queda sin pintar.

Arreglados en la 0.40: pincel en cielos (franjas de luz), pared pegada entre los pelos, postes finos, grano basto al ampliar, silueta en fotos casi negras (en Dream 2) y, vistos al probar, el cielo pintado sobre el agua y las nubes y cables tomados por lunas.

### Filtros
- KP5, KP7 y KU1 dan un salto al mover Carácter. Hace falta la carta de VSCO con KP5 en Carácter 0 y +3.
- Revisar FA1, KA3X, Carácter + Calidez e Intensidad 3/6.

## Aparcado
- Quitar datos internos que no se usan (2,8 MB menos): el usuario no lo quiere si hay riesgo de que vaya peor, y la app ya ocupa poco. Se deja como está.
- Pincel para corregir el sujeto: al usuario le parecía complicar las cosas.

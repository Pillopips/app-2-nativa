# Editor 2 — lista de pendientes

Al día el 24-12-2026, con la 0.42 de iPhone y la 0.4 de Android y PC. Orden decidido por el usuario: primero las Mejoras; los fallos y filtros de siempre van al baúl de secundarias.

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
- **Android y PC:** publicada la 0.4. Los detalles están en `ESTADO.md`. Falta, por orden:
  1. **Volver a medir en el Redmi con la 0.4** (Más → Medir la velocidad; ahora dice en qué se va el tiempo). Hechos los arreglos: ver «Velocidad» en `ESTADO.md`. Para comparar, la 0.3 (Mali-G68, foto 5214 × 6952, vista 1632): sin ajustes 108 ms, AU1 101, filtro + ajustes + grano 103, Dream 309, Dream 2 246, Impreso 70 450 (la primera vez 5,3 s), Impreso arcoíris 770, exportar 3,4–3,6 s. Si aún va justo, mirar qué parte manda antes de tocar nada. En el PC (3070) ya iba sobrado.
  2. ~~Sujeto nítido, Silueta e Impreso rosa y arcoíris.~~ Hecho en la 0.3.
  3. Capas, Doble exposición y Pincel.
  4. HDR (JPG «Ultra HDR») y RAW.
  5. Texto en los marcos Escáner y Tira 35 mm, historial, elegir varias fotos para guardar, organizar herramientas.
  6. ~~HUD nuevo de Windows con carpetas.~~ Hecho en la 0.4 (maqueta: https://claude.ai/artifact/Hmv6Po8nCDiLphBvp72CmZ, copia en `tools/maqueta-windows/`). Falta que lo pruebe el usuario en su PC. Capas, Pincel e Historial salen apagados hasta que se hagan. En ventanas de menos de 1000 px y en Android las carpetas todavía no se ven.
- **iPhone 0.43 (lo siguiente; pedido por el usuario el 24-12-2026, todo en una sola reinstalación):**
  1. **Control «Luna»**, aprobado («el ajuste que vamos a añadir»). Lo que ha visto en la 0.42: en cuanto pone un filtro la luna sale muy brillante, y esperaba un ajuste mucho más fuerte, como en los ejemplos.
     - Motivo: `Moon.fit` solo intenta que no quede más clara que en la foto (`techo` = brillo de la foto + 0,02); si ya era clara, sigue clara. Además no actúa si mide menos del 1,5 % del lado largo (con la cámara a 1x, siempre), si es creciente o si está casi toda quemada.
     - De 0 a 12, también sin filtro: baja el brillo de la luna y marca las manchas, solo dentro del disco. Que empiece ya subido (a lo automático le falta fuerza) y que en 0 no toque nada.
     - Tocar la luna para señalarla cuando la app no la encuentra (pequeña, creciente, cielo claro).
     - Dream e Impreso no cambian si no se toca el control. Nada de lunas inventadas: si está blanca del todo, solo se puede oscurecer.
     - Mirar también con el botón HDR encendido y apagado. Va en los tres sitios (`Luna.swift`, `luna.rs`, `luna.py`, `Develop.metal`) y en Android y PC.
  2. **Importar: ver una foto a pantalla completa** (`ImportScreen` en `PhotoImport.swift`). Propuesto: mantener pulsada una foto la abre; ampliar con los dedos, deslizar a la siguiente y ✓ para elegirla; un toque y dos toques, como ahora. Falta que diga si le vale así; su mensaje llegó cortado («y si…»).
- **Luna:** lo automático, hecho en la 0.42 de iPhone y la 0.2 de Android y PC.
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

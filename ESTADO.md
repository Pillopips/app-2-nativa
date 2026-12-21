# Editor 2 — estado para el siguiente chat

Última versión publicada: **0.35** (ver `nativa/project.yml`).

- IPA (enlace fijo): https://github.com/Pillopips/app-2-nativa/releases/download/ipa-nativa-latest/Editor2.ipa
- Se instala con Sideloadly desde el PC por cable.

## Cómo se trabaja
- Respuestas cortas, en español, sin jerga.
- Antes de tocar la app: decir qué se va a cambiar y esperar el visto bueno.
- Nunca soluciones de pago. Nunca publicar en VSCO.
- Dar siempre los enlaces (IPA, commit).
- Decir siempre si hace falta reinstalar.
- Proceso:
  - Probar la compilación en la rama `dev`.
  - Pasar a `main`; GitHub compila el IPA solo.
  - Borrar `dev`.
  - Cada versión sube `MARKETING_VERSION`.
- Sin reinstalar solo llega lo que está en `AppContent.files` (Content.swift), por ejemplo `stylefx.metal`, y solo si el código Swift no ha cambiado.
- Looks nuevos: estudiar a fondo las referencias y probar con imágenes propias, no con fotos del usuario.

## Looks nuevos (StyleFX.swift / StyleFX.metal)
Son Dream, Dream · sujeto nítido, Impreso 70 (normal, rosa y arcoíris). Se aplican después del revelado.

0.33:
- **Tono:** en Dream solo gira el fondo y las luces. El sujeto (máscara de Vision), la piel y lo casi gris no cambian.
  - 0.34: el resplandor que cae encima del sujeto sí gira, para que no quede una silueta de otro color.
  - 0.35: el sujeto solo se protege por dentro (sin halo) y sus luces fuertes (contraluz) giran con la escena. Probado también con fotos de día (`work/test4`).
  - Imágenes de prueba de Dream: fotos nocturnas gratuitas de Pexels con la máscara sacada con rembg (en `work/test3`, no en el repo).
- **Sujeto nítido:**
  - El sujeto queda a medio camino entre nítido y Dream.
  - Sin estelas ni resplandor encima.
  - El borde es suave.
  - El detalle fino recuperado está al 40 %.
- **Grano del usuario:** con los looks nuevos va encima del look (en `fxFinal`), sin desenfocarse.
- **Grano de los looks antiguos con grano:** si ya tenías grano puesto, al elegir filtro se queda el tuyo y el del look empieza en 0.
- **HDR:** se guarda más comprimido (Media 0,68 · Alta 0,77 · Máxima 0,82). El objetivo es que Máxima pese como mucho 15–20 MB.

## Por comprobar en el iPhone (0.33)
- Tono en Dream: ¿el sujeto se queda natural?
- Dream · sujeto nítido: ¿menos luces encima y menos definido?
- Poner grano y luego cambiar de filtro: ¿se mantiene?
- Peso del HDR en Media, Alta y Máxima.
- La foto del atardecer con Impreso 70: ¿siguen las manchas negras? Se arreglaron en 0.31.

## Pendientes
- Galería: cuando una foto tiene borde, no se nota bien si está seleccionada.
- Luz expansiva (looks Dream antiguos): quema mucho a valores altos. Se ofreció suavizarla; falta el visto bueno.
- Impreso 70:
  - Pequeño corte del rosa junto a los cables.
  - Las estelas de los neones salen finas.
- Pincel para corregir el sujeto si la detección falla. Al usuario le parece complicar las cosas; de momento no.
- Lista antigua: pincel en cielos, pestaña «Más usados», botón de favoritos visible, revisar exportaciones de FA1, Carácter + Calidez, Intensidad 3/6, KA3X, grano, RAW, curvas HDR, Capas, Looks de cámara, vídeo, Android/PC.

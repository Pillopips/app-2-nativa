# Editor 2 — estado para el siguiente chat

Última versión publicada: **0.38** (ver `nativa/project.yml`).

El usuario la dejó en pausa el 22-12-2026 y la retomó ese mismo día para hacer la sección Mejoras de `PENDIENTES.md`.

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

## 0.38
- **Galería 3x3** (`GalleryView`): `LazyVGrid` de 3 columnas, huecos 3:4 recortados por el centro, de lado a lado. Ajustes abajo a la izquierda y «R» abajo a la derecha. Foto elegida: oscurecida, con marco y ✓ (`selectedMark`).
- **Miniaturas a 720 px** (antes 480). Las antiguas se rehacen solas una vez (`sharpenOldThumbnails`), casi siempre desde la vista previa guardada.
- **«Más usados»** (`EditorPrefs.uses`): cuenta al guardar una foto con un filtro nuevo; la primera vez cuenta lo que ya hay en la galería. **Estrella** de favoritos junto a las pestañas (`favButton`), también en Dream.
- **Colores vivos (P3)** (`Develop.metal`, `wide`): el revelado y las tablas de VSCO siguen en sRGB; la parte del color que no cabe se guarda al principio y vuelve al final según cuánto color conserve la edición. No actúa con desenfoques de Dream ni en los looks nuevos. La base del HEIC HDR sale en P3 (`baseP3`).

## Looks nuevos (StyleFX.swift / StyleFX.metal / SkyFinder.swift)
Dream, Dream · sujeto nítido, Impreso 70 (normal, rosa y arcoíris). Se aplican después del revelado.

0.37 (arreglos de lo que vio el usuario en el iPhone):
- El cielo se busca en la foto ORIGINAL (`photo`), no en el revelado: con el Desenfoque de Dream alto todo parecía cielo. El cielo y el borde del sujeto se desenfocan lo mismo que la foto (`softened`).
- Cielo tapado por ramas: se empieza por la zona lisa y clara más grande de la mitad de arriba. En fotos oscuras o de interior no baja más allá del sujeto (`limit`, `isIndoor`).
- Pelo y bordes: la máscara se afina sobre la foto (filtro guiado, `maskFit/Coef/Fine`) y el color del borde sale del propio sujeto (`impOwn`).
- Silueta con borde más ancho, en proporción al tamaño de la persona.
- Luz expansiva (Dream antiguos): baja con el Desenfoque (`LookLibrary.render`) y solo hincha luces de verdad; antes salían bolitas en la cara.
- Miniaturas de Impreso con el sujeto protegido.

0.36:
- **Impreso 70 rehecho.** Orden: se pinta el cielo, se mueve la cámara (se barre toda la foto con el sujeto quieto), luces ámbar, halación, papel con relieve.
  - `SkyFinder` busca el cielo o fondo liso de cualquier color (antes los cielos cálidos no contaban). Con auroras o muchos postes juntos puede quedar algún trozo sin pintar.
  - Arcoíris con 7 paletas: Clásico, Petróleo, Violeta, Brasa, Esmeralda, Térmico, Pastel (`SKY_K` en el .metal).
- **Paletas en Dream** en lugar del deslizador Tono: Original, Petróleo, Violeta, Brasa, Esmeralda, Térmico (`PAL_*`). La piel casi no cambia.
- **Silueta tipo fantasma:** se borra a la persona de la escena y la sombra se pone al final; oscuridad pareja y borde que se deshace hacia los pies.
- **HDR:** en Dream e Impreso las luces ya brillan (`hdrGain`).
- **Sujeto:** si lo que detecta el iPhone son edificios o una calle, se usan solo las personas.
- **Memoria:** se sueltan las texturas al cambiar de recorte o look y tras exportar.

## Cómo probar looks sin el iPhone
- `tools/looks/`: prototipos en Python y `prueba/main.swift`, que pasa fotos por el motor COMPLETO de la app, con todos los deslizadores, en el Mac de GitHub (workflow «Prueba de los looks», rama `dev`). Las láminas salen en el registro en base64, entre «LAMINA nombre.jpg» y LAMINA-FIN. Si el trabajo sale «cancelled» es que GitHub no tenía Macs libres: relanzarlo.
- `imp2.py` y `dream3.py` son de la 0.36: lo de la 0.37 está solo en el código de la app.
- Fotos de prueba: gratuitas de Pexels. Nunca las del usuario. Enseñar solo el resultado.

- `tools/color/`: mide los colores vivos con el motor de la app. `tools/pantallas/`: abre la app en un iPhone simulado y saca capturas. Las dos van en el workflow «Prueba de pantallas y colores», rama `dev`.

## Por comprobar en el iPhone (de la 0.37)
- Impreso 70 en atardeceres, fondos lisos y de noche; las 7 paletas del arcoíris.
- Silueta a 50 y a 100: ¿el pelo ya no da un salto? Paletas de Dream.
- Neón, Autopista y Brasas con el Desenfoque bajo y alto: ¿sin bolitas en la cara?
- El grano de Impreso al ampliar mucho: al usuario se le veía basto en una captura; no se ha tocado.
- HDR con Dream: ¿brillan bien las luces o demasiado?
- Peso del HDR en Media, Alta y Máxima. Poner grano y cambiar de filtro: ¿se mantiene?

## Pendientes
La lista completa y ordenada está en `PENDIENTES.md`, junto a este archivo. Aquí quedan los detalles técnicos.

- Límites conocidos de la 0.37: Autopista a 100 deja franjas en la cara; en fotos casi negras la silueta a 100 se pierde; los postes finos casi desaparecen con mucho desenfoque; algún mechón grisáceo en el borde del pelo.
- Ajuste de Dream (sin meter): el «ejemplo 5» (negros más claros y cálidos, más grano) está cerca pero no le convence; se le enseñaron las pruebas B y C (`dream3.py`, `ref=2` y `3`). Falta que elija. En Dream Original queda un cerco verde cuando un cielo amarillo pasa a azul (en las paletas nuevas ya no).
- Filtros: KP5, KP7 y KU1 dan un salto al mover Carácter; hace falta la carta de VSCO con KP5 en Carácter 0 y +3 para saber si VSCO también lo hace.
- La rama `dev` de GitHub no se puede borrar desde Claude; la puede borrar el usuario en https://github.com/Pillopips/app-2-nativa/branches (no afecta).
- Símbolos del ejecutable: se pueden quitar (2,8 MB menos); se le preguntó y falta su respuesta.
- Pincel para corregir el sujeto si la detección falla. Al usuario le parece complicar las cosas; de momento no.
- Lista antigua: pincel en cielos, revisar exportaciones de FA1, Carácter + Calidez, Intensidad 3/6, KA3X, grano, RAW, curvas HDR, Capas, Looks de cámara, vídeo, Android/PC.

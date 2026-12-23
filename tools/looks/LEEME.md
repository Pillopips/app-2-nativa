# Banco de pruebas de los looks nuevos (Dream e Impreso 70)

- `fx.py`: réplica en Python de la 0.35 (looks antiguos) y funciones comunes.
- `dream12.py`: el Dream de la 0.39, con sus paletas (`PAL`): `dream12(img, P=PAL['Térmico'], blur=, grain=, mask=, sharp=)`.
- `imp3.py`: Impreso 70 de la 0.39 (la luna y las estrellas a la vista). `imp2.py`: el de la 0.36: `imp2(img, mascara, sky=None|'rosa'|'arco'|'petroleo'…, motion=…)`.
- `dream3.py`: el Dream de antes (0.36 a 0.38).
- `escenas/`: escenas de prueba propias. `motor_web.py`: recetas de `looks.json` en el editor web.
- `../procesador/`: los sombreadores de la app sin Mac ni iPhone.
- `prueba/main.swift`: pasa fotos por el motor COMPLETO de la app (todos los deslizadores) en el Mac de GitHub.
  Lo lanza `.github/workflows/prueba-looks.yml` en la rama `dev` y deja las imágenes en «Artifacts».
- Fotos de prueba: gratuitas de Pexels, nunca las del usuario.

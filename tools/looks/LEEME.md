# Banco de pruebas de los looks nuevos (Dream e Impreso 70)

- `fx.py`: réplica en Python de la 0.35 (looks antiguos) y funciones comunes.
- `imp2.py`: Impreso 70 nuevo (0.36): `imp2(img, mascara, sky=None|'rosa'|'arco'|'petroleo'…, motion=…)`.
- `dream3.py`: Dream con paletas y silueta (0.36). `ref=1` es el «ejemplo 5», `ref=2` y `3` las pruebas B y C.
- `prueba/main.swift`: pasa fotos por el código REAL de la app (StyleFX.swift + StyleFX.metal) en el Mac de GitHub.
  Lo lanza `.github/workflows/prueba-looks.yml` en la rama `dev` y deja las imágenes en «Artifacts».
- Fotos de prueba: gratuitas de Pexels, nunca las del usuario.

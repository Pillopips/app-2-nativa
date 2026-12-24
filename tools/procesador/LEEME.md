# Los sombreadores de la app, en el procesador

Sirve para probar los looks y las capas con el código de verdad sin Mac ni iPhone (y para cazar errores antes de gastar una compilación en GitHub).

1. `pip install opencv-python-headless numpy` y `python3 build.py`: convierte `StyleFX.metal`, `Develop.metal` y `DreamBake.metal` en bibliotecas de C++. Si hay un error de tipos, lo dice.
2. `sh cielo/compilar.sh`: compila el `SkyFinder.swift` de la app (dentro explica de dónde sacar el compilador). `sh pincel/compilar.sh`, el `BrushMask.swift`.
3. `python3 looks.py foto.jpg salida.jpg` y `python3 capas.py foto.jpg otra.jpg salida.jpg`.

`looks.py` repite las pasadas de `StyleFX.swift`: si allí se cambia una, hay que cambiarla aquí. No simula los 16 bits ni las matemáticas rápidas de Metal, así que la prueba del Mac de GitHub sigue haciendo falta.

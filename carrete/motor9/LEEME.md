# Motor 9: un carrete para sus atardeceres (31-12-2026). Está en la app desde la 0.8, más suave: ver `motor10`

Lo pidió: cielos rosas, naranjas y morados, luna llena, paisaje y **grano gordo**. Página con las pruebas: https://claude.ai/artifact/Tv5pn6kE4sY6MY8b8yVyJ7 . Dijo que sí el 31-12-2026, más suave.

**Propuesta: Kodak Ektachrome P1600 (EPH)**, diapositiva de ISO 1600. Tablas listas en `ektachromep1600.bin` (mismo formato que `peliculas.bin`).

## Por qué esta
- Cielos de 9 atardeceres (`tono.py`), rosa: Velvia cambia el tono −3° y lo refuerza ×1,75; los negativos (Gold, UltraMax, Superia, Kodak 800) lo aclaran 10-12 puntos y lo giran 12-20° hacia melocotón. La P1600: −1° y ×1,89, sin aclararlo.
- Grano: la hoja E-147 de Kodak da RMS **34 («Coarse»)** a densidad 1 y 48 µm; Velvia, 9; E100, 8. Medido igual en el motor (`rms.py`): 32 a densidad 1,22; 8,4 y 8,5 las otras.
- Superia 1600 también se hizo (`s1600.py`): mucho grano, pero los rosas se van a melocotón. No se propone.

## Cómo está hecha
1. `p1600.py`: curvas, sensibilidad y tintes de la hoja, digitalizados en Analog Medium Creator (Paulo Cunha Martins, CC BY-SA 4.0: **ponerlo en los créditos si entra**), sobre el armazón de la E100. Ojo: la densidad se guarda al revés (crece con la luz).
2. `exportap1600.py` y `junta2.py`: sacan las tablas. La E100 rehecha así sale idéntica a la de la app (diferencia 0).
3. `cero.py .6 -.08`: color a 0,60 y un pelín menos de luz. Con los números de la hoja salía con demasiado color: en 253 fotos reales de Lomography, el color es 0,75 veces el de Velvia. Así ajustada queda en 0,89: algo por encima, a propósito, por sus cielos. El tono verdoso de muchas de esas fotos (caducadas o en proceso cruzado) no se copia.
4. En `motor.cpp`, el filtro degradado de Velvia (`degradado`) también para ella: `F.id == "velvia50" || F.id == "ektachromep1600"`.

## Lo que le falta
- De día es dura: a contraluz las caras se quedan negras, más que con Velvia. En la página se dice que no es para todo.
- Para meterla: añadir las tablas a `peliculas.bin`, la línea de `degradado`, la película en `Datos.swift` (y en `diapositiva`), el crédito, y pasar las pruebas.

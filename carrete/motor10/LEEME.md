# Motor 10: tres carretes de grano gordo (31-12-2026). Están en la app desde la 0.8

Los pidió tras ver la página https://claude.ai/artifact/UqCYx2bnY2AKfVnABapRm7 : Ektachrome P1600 suave, ScotchChrome 1000 y Kodak Recording 2475. La Agfachrome 1000 también está hecha (`variantes.py`), pero **no la pidió**: no meterla.

**Norma nueva suya:** no enseñarle un look que se pasa y esperar a que lo vea él. Antes, medirlo contra fotos reales (tabla de abajo).

## De dónde salen
- **Ektachrome P1600**: curvas, sensibilidad y tintes de la hoja de Kodak, digitalizados en Analog Medium Creator (en los créditos). Luego más blanda y con menos color, para casar con fotos reales.
- **ScotchChrome 1000**: no hay hoja legible. Usa la física de la P1600; el color y el contraste salen de 218 fotos reales de la ScotchChrome 640T y de ampliaciones de 1995. El grano (RMS 43) es una estimación mía.
- **Kodak Recording 2475**: curva leída de la hoja de Kodak (DK-50, 6 min), ISO 1250. Más blanda que la hoja, para casar con fotos reales.

## Medido (medianas; L* de 0 a 100)
| | más oscuro (2 %) | medio | más claro (98 %) | contraste (desv.) | color | grano a 383 px |
|---|---|---|---|---|---|---|
| P1600, 117 fotos reales | 7 | 29 | 85 | 20,5 | 11,7 | 1,5 |
| P1600, motor | 13 | 45 | 85 | 20,9 | 14,0 | 0,3 |
| ScotchChrome 640T, 218 reales | 22 | 49 | 87 | 17,6 | 12,7 | 1,1 |
| ScotchChrome 1000, motor | 16 | 47 | 88 | 21,5 | 13,2 | 0,4 |
| 2475, 91 reales | 8 | 52 | 80 | 18,3 | - | 1,5 |
| 2475, motor, como en la página | 10 | 64 | 94 | 26,0 | - | 1,8 |
| 2475, motor, en la app | 10 | 58 | 86 | 23,1 | - | 1,5 |

Las fotos reales son de otras escenas (muchas de noche), así que el medio no se compara. El grano a 383 px de las diapositivas sale por debajo porque en las miniaturas de Lomography cuenta también la nitidez del escáner y el JPG; el grano de verdad se ajustó con el RMS (`rmsg.py`): 30 la P1600 y 36 la Scotch, a densidad 1,1.

Los 12 que ya estaban, comparados igual con 100-300 fotos reales cada uno: contraste y color normales. Ektar y Superia, algo más de color que la foto típica. No se han tocado.

## En el motor (solo afecta a estas películas)
- Tabla nueva y optativa `película/copia` {negro, blanco, gama}: la 2475 nunca llega ni al blanco ni al negro (`grises`). Con poca luz, su base sigue siendo el negro de la copia (`hondo_bn`).
- `degradado` (el filtro de Velvia) vale también para las diapositivas de ISO más de 700.
- Diapositivas de ISO más de 700 en la desechable: con sol salían en blanco (5,7 pasos de más). Ahora, 1,2 como mucho.

## Cómo repetirlo
`p1600.py` (motor9) → `hace.py` → `exportag.py` → `une.arma(variantes.V)` → `ajusta.py` (medidas) → `mete.py` (a `peliculas.bin`). Rutas de `/home/claude`: cambiarlas.
- `igual.py`: las 15 películas de la 0.7 salen idénticas, punto por punto, con el motor nuevo.
- `visor8.py`: el visor contra la copia, diferencia 1,7-2,7 (las de antes, 2,0-2,5). `papeles8.py`: negativo, papeles y hoja. `luces.py`: de pleno sol a casi noche con las tres cámaras.
- `san.cpp`: todo el motor con los vigilantes de memoria, de números y de hilos del compilador, también con visor, prueba y revelado a la vez: ningún fallo. `g++ -O2 -g -std=c++17 -ffast-math -fsanitize=address,undefined -IMotor san.cpp Motor/motor.cpp`, y con `-fsanitize=thread`.

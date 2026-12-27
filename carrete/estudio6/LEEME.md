# Estudio de cámaras míticas y más carretes (27-12-2026)
Lo pidió así: «no añadas, solo estúdialos a fondo y deja la simulación lista por si hay que añadirla». **Nada de esto está en la app.** Vive en la rama `carrete-camaras`; la rama `carrete` (la que compila y publica) sigue igual.

## Qué hay
- `trazador.py`, `recetas.py`, `recetas.json`, `analiza.py`: sigue los rayos por cada objetivo. Las recetas son de patentes (número en cada una). `python3 recetas.py` comprueba la focal de todas.
- `exporta_lentes.py` → `lentes.bin`: por cada cámara, diafragma, capa y distancia al centro, dónde caen 72 rayos y con qué inclinación. El motor (`atraviesa` en `motor.cpp`) construye cada punto de la película con esos rayos: nitidez, cometas, viñeteo, deformación, color de los bordes y curvatura de campo salen solos. La inclinación permite sumar el desenfoque por distancia y la película curvada de las desechables.
- `con_lente` y `programa_de` en `motor.cpp`: lo que no es la lente (velocidades, diafragmas, foco fijo o por zonas, medio formato de la Pen).
- `exporta3.py` → `peliculas3.bin`: las 13 películas de la app y 27 candidatas. `separa.py` + `cerca.py`: cuánto se distingue cada una.
- `igual6.py`: las tres cámaras de la app salen iguales con el motor viejo y el nuevo, salvo redondeo (un nivel de 255 en uno de cada 100.000 valores). `carta6.py`: puntos de luz para ver la mancha. `foto6.py`: fotos reales.

## Cámaras (nombre para `carrete_revela`)
| | receta | seguridad |
|---|---|---|
| `quicksnap` | US 6,335,835 ej. 3 (Fuji), a 32 mm f/10, película curvada | es de Fuji y para desechable; no se sabe si es la de la QuickSnap. La cantidad de borrosidad de las esquinas (10+26 µm) sale de las reseñas, no de la patente: la lente de molde es peor que el diseño |
| `mju2` | JP 3610160 ej. 1 (Olympus) | muy probable |
| `pen` | Tessar de la Konica C35 a 28 mm, en 18x24 | prestada: mismo tipo (4 lentes, 3 grupos), no la suya |
| `t2` | Tessar de la Konica C35 a 35 mm f/3,5 | prestada: mismo tipo y diafragma detrás, no la de Zeiss |
| `c35` | US 3,615,126 ej. I (Konica C35) | la suya casi seguro. La patente trae dos erratas: con d2 = 0,0354 (dice 0,0270) cuadran a la vez focal 1,0000 y foco trasero 0,7658; con nu4 = 36,5 (dice 26,5) se juntan los colores |
| `xa2`, `l35af`, `gr1` | US 4,303,313, US 4,457,596, US 5,760,973 | las suyas. Comprobación: la deformación de la XA2 sale 2,07 % y la patente publica 2,2 % |
| `konica` | US 5,631,777 ej. 4 | desechable genérica; bordes muy rotos |

Los programas de exposición de mju II, T2, XA2, L35AF, C35 y GR1 respetan sus extremos publicados; el tramo de en medio es una recta supuesta.

## Para meter una cámara en la app
1. Pasar `Motor/motor.cpp` de esta rama a `carrete` y añadir `lentes.bin` a los recursos (4,6 MB con las nueve; `exporta_lentes.py` puede sacar solo las elegidas).
2. En Swift, llamar a `carrete_abre` también con `lentes.bin` (ya admite varios archivos).
3. Añadirla al selector con su focal, sin zoom. La Pen necesita encuadre 4:3 y el recorte de 28 mm en medio formato (unos 40 mm).
## Para meter un carrete
Sacarlo con `exporta3.py` (dejar solo los elegidos: unos 340 kB cada uno) y añadirlo a la lista de Swift.

## Lo que se vio
- A pleno sol todas cierran y se parecen mucho; se separan de cerca, con poca luz y en las esquinas.
- Lo que más falta para el «look desechable» es el **flash**: sin él, de noche la QuickSnap se queda 6 pasos corta.
- `Fujifilm 400` y `UltraMax 400` son iguales en la app a propósito (misma física). Gold, Portra 400 y UltraMax se distinguen poco entre sí (1,3-1,7 de diferencia media de color); revisar si el usuario dice que se parecen demasiado.
- Tarda 1-2 s más por foto en el ordenador de pruebas (2 núcleos). Sin medir en iPhone.
- Nada se ha contrastado con fotos reales hechas con esas cámaras.

## Créditos
Perfiles de película: Fotufilm (https://fotufilm.com), © MUAStudio Inc., CC BY-SA 4.0, modificados. Tabla de espectros: Athanor 2027, CC BY-SA 4.0. `peliculas3.bin` se comparte con la misma licencia. Recetas leídas a través de https://github.com/ronbuening/LensVisualizer (solo los números).

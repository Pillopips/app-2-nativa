# Motor 0.2: la película ajustada con negativos de verdad

Se ejecuta en una carpeta con motor3 y motor4 copiados dentro. Ninguno de estos programas va en la app: sacan los números que la app lleva en `peliculas.bin`.

- `espectro.py`: de los tres números de un punto al espectro más probable de ese color y a lo que recibe cada capa de la película (con las lecturas de Athanor 2027).
- `real2.py`, `ajuste3.py`: el modelo contra negativos reales; ajustan los frenos entre capas, la sensibilidad y la fuerza de los tintes, y se comprueba en fotos que no han visto. Resultado en `fis_*.npz`.
- `exporta2.py`: escribe `peliculas.bin`. Fujifilm 400 (fabricada en EE. UU.) usa la física de UltraMax 400: sus curvas publicadas no cuadraban con dos negativos reales. Superia lleva las curvas enderezadas: publicadas tal cual, los grises salían magenta.
- `lab.py`, `lab2.py`: un negativo real por nuestro escáner contra la copia de un Noritsu.
- `curva14.py`: cuánto contraste y color le mete el iPhone 14 Pro al HEIC, contra su propio RAW.
- `app2.py`: el motor de la app (C++) con distancias, recorte de personas y caras, como en el iPhone. `iph.py`, `prol.py`, `trece.py`, `grises.py`, `grano2.py`: pruebas sobre fotos de iPhone, un ProRAW, todas las películas, una rampa de grises y con todos los cristales.

## De dónde salen los datos
- Athanor 2027, de Paulo Cunha Martins (Alchemy Color), CC BY-SA 4.0 (https://creativecommons.org/licenses/by-sa/4.0/). Se han pasado sus lecturas espectrales a una tabla por color para cada capa.
- gold200-dataset, de DhaliwalX, CC BY-SA 4.0. Se han usado tres negativos para medir la ganancia de las luces del escáner.
- Perfiles de película de Fotufilm (Fotufilm y MUAStudio Inc.), CC BY-SA 4.0. Se han ajustado frenos, curvas y tintes.
- `peliculas.bin` sale de esos datos, así que se comparte con la misma licencia, CC BY-SA 4.0.

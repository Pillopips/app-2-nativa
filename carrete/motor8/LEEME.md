# Motor 8 (0.6): Velvia, LomoChrome, papel, negativos y visor

El motor de la app es el de verdad: `app/Motor/motor.cpp`, con `papel.hpp` y `visor.hpp` dentro. Aquí está el banco para probarlo en un PC.

- Montar: `sh monta.sh RUTA_DEL_REPO` del `material.zip` (página privada «Pruebas de Carrete»). Luego compilar el motor de la app:
  `g++ -O3 -march=native -ffast-math -std=c++17 -shared -fPIC -o /tmp/lib06.so app/Motor/motor.cpp -lpthread` y usar `banco8.py` (LIB, TAB).
- `tablas.py` hace `peliculas.bin`: las tablas de la 0.5, las de Velvia y LomoChrome (`tablas-0.6.bin`), los espectros de tintes y papeles (`E:`) y los ajustes para carretes viejos (`V:`, de `viejos8.py`).
- **Ojo con `-ffast-math`:** nada de NaN ni `isfinite`; no funcionan.

## Comprobado (30-12-2026)
- Los demás carretes no cambian: 12 películas y 3 fotos, diferencia máxima 0 contra la 0.5. Solo cambia Velvia, y es igual al banco aprobado.
- Papel contra el banco de Python: diferencia media 0,2 a 0,4 (es la nitidez del escáner, que aquí también se pone). Hoja: misma luz hasta el tercer decimal.
- Grises neutros en UltraMax y los dos LomoChrome con los cuatro papeles. CineStill de día sale azul, como en el escáner.
- LomoChrome en papel salía con la mitad de color: su color medido está en la firma del escáner. Ahora los tintes guardados también la llevan.
- Luz de +2 a −2: sube siempre en los 11 carretes, sin quemar (Tri-X a +2, un 9 % de blanco).
- Visor contra la foto (5 RAW de iPhone, 7 carretes): sin carrete 11,2; con carrete 4,5; medido en ese iPhone 3,7.
- Negativo guardado: JPG de 3130 puntos con los tintes en 8 bits, de 1 a 1,3 MB. Una copia en papel tarda 0,6 s en 2 núcleos lentos.
- Carretes viejos (tintes sacados de la copia): negativo 2,4 a 4 de media; en papel, 2 a 3.

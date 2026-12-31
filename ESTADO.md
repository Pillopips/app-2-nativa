# Editor 2 — estado para el siguiente chat

Última versión publicada en iPhone: **0.45** (28-12-2026; ver `nativa/project.yml`). **Hay que reinstalar.** En Android: **0.9** (28-12-2026). En PC: **0.10** (31-12-2026).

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
- Looks nuevos: estudiar a fondo las referencias y probar y enseñar siempre con FOTOS DE VERDAD libres (`tools/looks/fotos_reales.py`), no con dibujos ni con fotos del usuario.

**Lo siguiente:** que el usuario pruebe la luna (los tres) y la 0.9 en el Redmi y en el PC; sigue faltando la medida de velocidad del Redmi. En el PC, la 0.10 se instala a mano una última vez; con la siguiente se verá en su Windows 10 si entra sola y sin aviso. El HDR de Android y PC está aparcado (decidido el 25-12-2026). Los detalles, en `PENDIENTES.md`.

**Aparte:** «Carrete» (cámara de película virtual) va en otro chat y en la rama `carrete`. No mezclarlo con esto hasta que el usuario lo diga.

## 0.10 de PC (se actualiza sola)
Solo Windows. iPhone y Android no cambian; en la publicación, el APK sigue siendo el mismo archivo de la 0.9.

- **Dos números de versión** en `compose/app/build.gradle.kts`: `ver` (PC) y `verAndroid`. **Para que la app del PC avise hay que subir `ver`.** Si `verAndroid` no cambia, al publicar se vuelve a poner el APK que había.
- **`Editor2-Windows.json`** (en `android-pc-latest`, lo hace el trabajo «publicar»): versión, tamaño y huella SHA-256 del instalador. La app lo lee al abrirse; no usa claves ni envía nada (se presenta como «Editor2»).
- **`Actualiza.kt`** (solo escritorio): el aviso abajo a la derecha, la descarga, la comprobación y «Buscar actualizaciones» en la información de la app (`masAcerca`). `Raiz` es la app con el aviso encima. Si se están guardando o importando varias fotos (`Mesa.enMarcha`), espera.
- **`editor2.iss`**: la versión nueva se prepara en `{app}\nueva` con la app abierta; solo al final la cierra como con la ✕ (lo que haya a medias queda como borrador), cambia una por otra y la abre. Si algo no se deja mover, vuelve a poner la de antes. La app está cerrada unos 2 segundos.
- **El aviso de Windows:** sale por la marca de «viene de internet» que pone el navegador (`Zone.Identifier`). Comprobado en el Windows Server 2025 de GitHub con SmartScreen encendido: el mismo instalador, con marca, da el aviso azul; sin marca, se abre. Lo que descarga la app no la lleva. **Sin comprobar en Windows 10 ni con el antivirus del usuario.**
- **Pruebas:** `compose/pruebas/actualizar.ps1` pulsa el botón con el ratón: sin internet, huella mala, descarga cortada, archivos cogidos por otro programa, instalador parado a la mitad, la buena con una foto abierta, descarga desde GitHub y desinstalar. Con `-Publicada` (trabajo «comprobar», después de publicar), una 0.0.1 de mentira se actualiza a la publicada.

## 0.45 de iPhone y 0.9 de Android y PC (la luna sin cerco, «Resplandor» y «Tamaño»)
Lo vio el usuario en un atardecer con nubes: un cerco gris alrededor de la luna.

- **Por qué salía:** con resplandor, el radio de la luna se medía hasta el doble (contaba el resplandor), y el cielo de detrás se tomaba como un solo brillo para todos los lados.
- **Ahora:** `refine`/`afina` mide el disco sin el resplandor; el cielo de detrás es un campo de 15 números sacado del borde de la zona (`background`/`fondo`), y la luz de la luna se resta en luz lineal según la distancia (`shed`/`suelta`). Así las nubes de alrededor se quedan. Medido contra las mismas escenas sin luna, el cerco baja a menos de la mitad (0,031 → 0,012) y a ojo no se ve.
- **«Resplandor»** (`moonGlow`, 0 a 12; a 0 no hace nada): conserva o añade luz alrededor aunque se baje el brillo de la luna. Funciona también con la Intensidad a 0. Lo pidió él.
- **«Tamaño»** (`moonSize`, −6 a 6): hasta dónde llega la corrección. Con resplandor, por debajo de 0 lo que baja es cuánto se quita (si se acortara la zona saldría otra vez un cerco). Al moverlo, un círculo enseña hasta dónde llega.
- Los 40 números de la luna van en el mismo orden en `Luna.swift`, `luna.rs`, `luna.py` y la estructura `Extra` de `Develop.metal`.
- **Comprobado:** `motor/pruebas/luna.py` (21 escenas y 17 fotos, los tres iguales), `comparar.py` con y sin `--luna`, `orden.py`; en el Mac de GitHub, la lámina `F-luna-luz` de «Prueba de los looks». Las fotos sin luna no cambian.

## 0.9 de Android y PC (texto en los marcos, historial, varias a la vez y organizar)
- **Texto en Escáner y Tira 35 mm** (`motor/src/texto.rs`): lo mismo que `FrameText.swift`: la película, los números y los datos de la foto (cámara, ISO, velocidad, diafragma, focal y fecha). La letra es Courier Prime (libre, `motor/fuentes`), porque la del iPhone no se puede repartir. El nombre y el día se los da la app al motor (`Estudio.sesion` → `Motor.nombra`): **abrir siempre las fotos con `Estudio.sesion`**, no con `Motor.abre`.
- **Historial** (`Historial.kt`): lo que lleva la foto, con una ✕ para quitar cada cosa. En el móvil, en «Más»; en el PC, en su pestaña, que además enseña los pasos para volver a cualquiera (se borran al salir de la foto).
- **Varias a la vez en el móvil** (`PantallaEstudio.kt`): «Elegir» arriba, o mantener pulsada una foto: guardar, compartir, copiar y pegar edición o eliminar (ahora pregunta antes). Se ve por dónde va y se puede parar; mientras, la pantalla no se apaga y no se abren fotos (memoria).
- **Organizar** (`Organizar.kt`): en el móvil, la barra de herramientas, los favoritos y las fórmulas («Más» → «Organizar barra de herramientas»); en el PC, los apartados de Ajustes («Organizar los apartados», al final del panel). Se guarda en `preferencias.json` (`herramientas`, `apartados`).
- **Pruebas:** la ventana estrecha del PC enseña las pantallas del móvil (capturas `70` a `80` de «pantallas»).

## 0.8 de Android y PC (RAW)
El iPhone no cambia. Las fotos que no son RAW salen idénticas píxel a píxel a la 0.7 (18 ediciones y 2 exportaciones, en un JPG y un HEIC).

- **`motor/src/crudo.rs`**: el archivo lo descifra `rawler` (Rust, libre, LGPL 2.1, sin nada que instalar) y el revelado es propio. Orden: negro y blanco del sensor → balance de la cámara → luces quemadas → color de cada punto (RCD en los sensores normales; uno propio para los X-Trans de Fuji) → ruido (según el que tenga la foto: el de color casi entero, el de claridad a medias) → color real en P3 → exposición y curva → nitidez.
- **Parecido al iPhone:** la curva y la saturación (`CURVA`, `SATURA`) están ajustadas contra lo que revela Apple en 23 cámaras (láminas del workflow «Prueba de RAW»): una sola curva vale para todas. Con la misma exposición, los colores medios quedan a unos 3 puntos de 255 (la Nexus 5X no: Apple no corrige el viñeteo de los móviles y nosotros sí).
- **Exposición:** la que deja la foto tan clara como el JPG que la cámara guarda dentro (`exposicion`). Sin JPG, +0,8 pasos. En dos de 18 cámaras (DJI y Ricoh GR III) no coincide con la de Apple.
- **DNG:** corrección de luz por zonas (`GainMap`), deformación del objetivo (`WarpRectilinear`), equilibrio analógico y mapa de luz (`ProfileGainTableMap`: ProRAW y Samsung). El del ProRAW se aplica a medias (raíz) con su propia curva: es lo que cuadra con Apple, pero solo hay UN ProRAW de muestra.
- **Más de 8 bits:** el RAW entra en la gráfica en 16 bits por color, o en 10 si pasa de 30 MP en Android (70 en PC) para ahorrar memoria (`Hondo` en `foto.rs`). De ahí el margen en sombras y luces.
- **Al abrir** se revela en pequeño (`pequena`); entero, solo al exportar. ProRAW de 48 MP con 2 núcleos: abrir 3 s, exportar 9 s, 0,8 GB de pico. **Falta medirlo en el Redmi.**
- **Si no se sabe leer**, se usa el JPG grande de la cámara y se avisa (`clase` = 2). Probado con archivos cortados y con una cámara inventada.
- El JPG que sale lleva los datos de la foto (cámara, fecha, objetivo, exposición y sitio).
- **Interfaz:** marca «RAW» en las miniaturas; en el PC se eligen y se arrastran como cualquier foto; en Android, el botón «Archivos y RAW», porque la galería no siempre los enseña.
- **Pruebas:** `motor/pruebas/raw.py` (los 29 RAW; la Fuji X100V de muestra es negra de verdad, también en Apple). En GitHub, un NEF en Android, Windows y las pantallas.

## 0.7 de Android y PC (Capas, Doble exposición, Pincel y fluidez)
El iPhone no cambia. Comprobado: 375 ediciones en tres fotos, idénticas píxel a píxel a la 0.6 (salvo las fugas con semilla, ver abajo).

- **Capas y Doble exposición** (`Capas.kt`; en el motor, `pila`, `apila` y `con_tomas` de `sesion.rs`): lo mismo que `Layers.swift`, `LayersUI.swift` y `DoubleExposure.swift`, con el mismo JSON (`layers`). `motor/pruebas/capas.py` compara los 8 modos, las 6 mezclas, marcos, recortes y tomas con el código del iPhone: iguales salvo redondeo.
  - En el móvil: pestaña «Capas» de Efectos y la herramienta «Doble exposición». En el PC: las dos en «Capas».
  - Las fotos de encima se guardan en `estudio/capa-….jpg`; las que ya no usa nadie se borran solas pasado un día.
  - Al pegar una edición o usar una fórmula van los filtros, fugas y polvo, pero no las fotos, las tomas ni lo pintado (`Edicion.para`).
  - Al exportar, las capas de filtro se revelan también por trozos: 4 filtros en una foto de 36 MP suman unos 200 MB (no 170 por capa). Con 4 looks de Dream e Impreso a la vez, 1,3 GB en total.
- **Pincel** (`pincel.rs`): es `BrushMask.swift` paso a paso; `motor/pruebas/pincel.py` los compara y dan lo mismo, bit a bit. Cada trazo es una versión (`maskVer`, solo con la foto abierta), y por eso deshacer y rehacer van con el historial. Se guarda en `estudio/<id>.pincel`, con el formato del iPhone.
  - En el PC, el botón izquierdo pinta, el derecho mueve la foto y la rueda amplía. En el móvil, dos dedos amplían.
- **Fluidez** (`looks.rs`, `toca`): cada textura de Dream e Impreso lleva un sello que resume con qué se hizo; si al repetir una pasada saldría lo mismo, no se hace. Qué números mira cada sombreador lo saca el traductor («usa» en `kernels.json`). **Cada resultado tiene que tener su propia textura (su nombre)**; si dos pasadas comparten una, se pierde el ahorro.
  - Con una gráfica simulada, al mover Intensidad o Ruido: Dream, de 2600 a 70 ms; Dream 2, de 1300 a 110; Impreso, de 3200 a 270; arcoíris, de 5300 a 350. Desenfoque, entre 2 y 5 veces menos. Exposición: en Dream casi igual; en Impreso, un tercio menos. **Falta medirlo en el Redmi.**
  - Si a la mitad de tamaño un aparato sigue por encima de 60 ms, mientras se mueve el control va a la tercera parte (`Modelo.kt`, `medio`).
  - Cambiar la opacidad, la mezcla o el sitio de una capa no vuelve a revelar la foto (`debajo`, `capas`).
  - «Medir la velocidad» cambia algo en cada vista: si no, mediría lo ya guardado.
- **Fuga «Aleatoria»** (`azar.rs`, `tools/azar/`): la misma semilla daba otra fuga en cada gráfica, porque el último bit de la cuenta lo cambia todo. Ahora los números se hacen en el procesador, con el orden y los redondeos de una gráfica de Apple (sacados de un Mac de GitHub). Las 24 fugas de prueba salen como en los sombreadores del iPhone. Las fotos con esa fuga, o con cualquier fuga con semilla, cambian de forma en Android y PC.
- **Traductor:** `developP` (lo básico y el pincel) y `developD` (todo menos HDR); `SOLO_AQUI` son los dos cambios que no lleva el iPhone.
- **Instalador de Windows:** si había dos ventanas de Editor 2 abiertas solo cerraba una y se paraba; ahora las cierra todas.

## 0.44 de iPhone y 0.6 de Android y PC (los ajustes, antes del filtro)
Lo vio el usuario en el PC: al bajar la exposición con un filtro puesto, lo quemado por el filtro se ponía gris, y el tono de piel no hacía casi nada. Venía del primer editor web y estaba igual en los tres.

- **El orden** (`Develop.metal`, «EL ORDEN»): exposición, balance, pincel, luces, sombras, blancos, negros, contraste, suavizar luces, saturación, piel y HSL → filtro de VSCO → flash y fugas, desvanecido, tono dividido, curvas, viñeta, capas y grano. La luna se ajusta lo primero, como si fuera parte de la foto.
- **No cambia nada** sin filtro de VSCO (Dream, Impreso, looks de película), ni con filtro sin ajustes, ni con filtro y solo efectos: 39 casos comprobados contra la 0.43. Las fotos con filtro Y ajustes sí cambian de aspecto (el usuario lo sabe). En Android y PC sus miniaturas se rehacen solas; en el iPhone, al volver a guardar la foto.
- **`motor/pruebas/orden.py`:** ajustar y filtrar de una vez tiene que dar lo mismo que ajustar, guardar, reabrir y filtrar. Pasarla siempre que se toque el revelado. **Lección:** comparar una versión con otra no encuentra los errores que están en las dos; hay que probar también filtro y ajustes a la vez y que el resultado tenga sentido.
- No se sabe en qué orden lo hace VSCO. Para saberlo: exportar desde VSCO la misma foto con AU1, y con AU1 y exposición −3.

**Windows (también en la 0.6):**
- **Instalador nuevo** (`compose/instalador/editor2.iss`, Inno Setup, gratuito) en lugar del de jpackage, que se cerraba sin decir nada si la versión ya estaba puesta y, con la app abierta, preguntaba en inglés. Ahora cierra la app él mismo (lo que haya a medias se guarda como borrador), quita la versión vieja, avisa al acabar y abre la app. Las fotos están en otra carpeta (`Editor 2 datos`) y no se tocan. Prueba: `compose/pruebas/instalador.ps1`.
- **HEIC, HEIF y AVIF** (`foto.rs`, `abre_heif`): dos lectores en Rust que van dentro de la app (`zune-heic`, que da lo mismo que libheif, y `heifer` para lo que ese no abre). Respetan los colores del iPhone y los datos de la foto. Todavía sin su HDR.
- **Arrastrar** fotos y carpetas a cualquier sitio de la ventana (`Arrastre.kt`), también con una foto abierta. Siempre copia, nunca mueve. Si algo no se puede abrir, lo dice. Prueba con el ratón de verdad: `compose/pruebas/arrastrar.ps1`.
- **Importar carpeta:** si no tiene fotos sueltas, mira en las carpetas de dentro.

## Android y PC (desde el 23-12-2026)
El usuario da la app de iPhone por terminada (solo parches pequeños) y quiere Android y PC «terminados y funcionales». Su móvil es un Redmi Note 12 Pro y su PC un 5700X3D con una 3070.

- Android (enlace fijo): https://github.com/Pillopips/app-2-nativa/releases/download/android-pc-latest/Editor2.apk
- PC (enlace fijo): https://github.com/Pillopips/app-2-nativa/releases/download/android-pc-latest/Editor2-Windows.exe
- **`motor/`** (Rust + wgpu): NO se escriben sombreadores a mano. `motor/traductor/` convierte los `.metal` del iPhone en `motor/shaders/*.wgsl`. Si cambia un `.metal`: `NAGA=naga motor/traductor/generar.sh`. Las tablas salen de `nativa/Resources`.
  - Exporta por trozos de 2048 px (una foto de 43 MP usa unos 600 MB). `puente.rs` es lo que llama Kotlin.
  - `motor/pruebas/comparar.py` compara con el código original del iPhone (necesita `tools/procesador/build.py`): los 217 filtros, igual salvo redondeo. El grano, la «Tinta» y la «Película 35» llevan un ruido que cambia un poco de una gráfica a otra: es normal.
  - `motor/muestras/`: con ellas la propia app comprueba sus colores en cada aparato (Más → Medir la velocidad). Si cambia un filtro o un look, volver a hacerlas con `motor/pruebas/muestras.py`.
  - En Windows, sin Vulkan, usa DirectX 12 con el compilador moderno (`static-dxc`); con el antiguo salía todo negro.
- **`compose/`** (la misma interfaz para los dos): el código común va en `app/src/shared`; lo propio de cada uno, en `Sistema.kt`. La edición se guarda con el mismo JSON que en el iPhone. `app/firma.jks` es una firma de pruebas, a la vista a propósito: sirve para que una versión nueva se instale encima de la anterior.
- **Workflow «Editor 2 para Android y PC»**: compila, abre la app en un Android simulado y en Windows y saca capturas en el registro (base64). En `main` además publica los enlaces. Aquí no se puede compilar Kotlin (Maven no deja conectar): los errores se ven en GitHub.

- **Sujeto** (`red.rs`, `redes/`, `Sesion::sujeto`): dos redes U²-Net (Apache 2.0) que corren en la gráfica con un ejecutor propio (`shaders/red.wgsl`), una vez por foto y sin internet. Primero las personas (44 MB, pesos en 8 bits); si no hay, un objeto que destaque sin dudas (2 MB, 16 bits). Si la red duda (calles, paisajes), la foto se queda sin sujeto. Los `.bin` salen de `redes/prepara.py`.
- **Cielo** (`cielo.rs`): es `SkyFinder.swift` paso a paso; `motor/pruebas/cielo.py` los compara y dan lo mismo. No hay «interior / exterior» como en el iPhone (Vision).
- `motor/pruebas/sujeto.py`: sujeto nítido, Silueta e Impreso con cielo frente al código del iPhone.

- **Ventana ancha del PC** (1000 px o más; por debajo, la distribución del móvil): `Escritorio.kt` (piezas: barras con número que se escribe, buscador, listas, avisos), `EditorAncho.kt` y `EstudioAncho.kt`. Maqueta aprobada: `tools/maqueta-windows/`. Será también el HUD del navegador.
  - **Carpetas:** en `estudio/indice.json` (ahora `{carpetas, fotos}`; el formato antiguo se sigue leyendo). `Estudio.kt` tiene las carpetas, el orden, la fecha de la foto (EXIF, `foto.rs`) y las miniaturas, que se hacen solas la primera vez que se ven.
  - «Importar carpeta del PC» abre la ventana de Windows desde el motor (`rfd`). Atajos: `main.kt`.
  - `Prueba.kt` maneja la ventana sin pantalla, con clics de verdad (trabajo «pantallas», solo en `dev`, unos 6 minutos): es lo más rápido para ver si compila y cómo queda.

- **Velocidad** (0.4; mismo resultado píxel a píxel, comprobado con 112 ediciones en dos fotos contra el motor de la 0.3):
  - Al traducir los sombreadores, las tablas de números se copiaban enteras por cada píxel. Ahora van en un búfer (hueco 15, «tablas» en `kernels.json`).
  - `developB` y `developM`: el revelado sin lo que no se usa (LIGEROS en `traductor/metal2glsl.py`); el motor elige. `develop` entero queda para HDR, pincel y capas. En el Android simulado el revelado pasa de 6,0 a 1,3 s; en Windows sin gráfica, de 1,9 a 1,0 s. En el Redmi, abajo.
  - Al mover un control, si el aparato va lento (más de 45 ms por vista), se revela a la mitad de tamaño y al parar se rehace entera (`Modelo.kt`, `Sesion::vista` con `rapida`).
  - A la persona se la busca a trocitos nada más abrir la foto (`Sesion::adelanta`).
  - Los píxeles vuelven por una memoria con caché aunque wgpu no la dé (`propia` en `gpu.rs`), y se aprovechan texturas y búferes de una vista a otra.
  - **En el Redmi** (Mali-G68, foto de 5214 × 6952, vista de 1632; milisegundos por vista, y entre paréntesis al mover un control):

    | | 0.3 | 0.6 |
    |---|---|---|
    | Sin ajustes | 108 | 11 (4) |
    | Filtro AU1 | 101 | 13 (4) |
    | Filtro, ajustes y grano | 103 | 18 (5) |
    | Dream | 309 | 219 (91) |
    | Dream 2 | 246 | 147 (78) |
    | Impreso 70 | 450 | 344 (132) |
    | Impreso arcoíris | 770 | 680 (249) |
    | Exportar | 3,4 a 3,6 s | 1,4 a 1,5 s |

    A eso se suman unos 8 ms para pasarla a la pantalla. La primera vez que se pone Impreso, 5,0 s buscando a la persona (con una foto de 1080 × 1920, 2,5 s). Los colores, iguales que en el iPhone (diferencia máxima, 1 de 255).
  - «Medir la velocidad» dice ahora en qué se va el tiempo y cuánto tarda al mover un control. En el PC: abajo a la izquierda en el Estudio, «Editor 2 · versión», con una foto elegida.

- **Luna** (0.5; `luna.rs`, `ControlLuna.kt`): lo mismo que la 0.43 del iPhone, con los mismos nombres en la edición (`moon`, `moonAt`).
  - Comprobado: `motor/pruebas/luna.py` (la cuenta, contra `luna.py`: 15 escenas y 17 fotos, iguales), `comparar.py --luna --filtros` (los 217 filtros en dos fotos con luna, igual que el código del iPhone salvo redondeo) y 147 ediciones de fotos sin luna, idénticas píxel a píxel a la 0.4.
  - En el móvil es una herramienta más; en el PC, un apartado de Ajustes que se cierra solo al salir de la foto. Mientras está a la vista, la foto va sin marco y un toque (o clic) suelto señala la luna (`Lienzo`, `toque`). En el PC, abrir el apartado no cambia la foto aunque no lleve filtro (en el móvil sube a 8, como en el iPhone: ahí hay ✕).
  - `mnDim` (el brillo extra del HDR) llega al sombreador, pero no hace nada hasta que haya HDR.
  - Fotos para las pruebas automáticas: `compose/pruebas/luna.jpg` (la ve sola) y `luna-creciente.jpg` (hay que señalarla).

Hecho en la 0.5: el control «Luna».
Hecho en la 0.4: HUD nuevo de Windows con carpetas, varias fotos a la vez (guardar, pegar edición, mover), miniaturas al importar varias (salían vacías) y la ventana se puede cerrar con una foto a medias sin perder la edición.
Hecho en la 0.3: Dream y Dream 2 · sujeto nítido, Silueta, Impreso 70 rosa y arcoíris con sus 7 paletas.
Hecho en la 0.2: la luna (ver 0.42).
Hecho en la 0.1: Estudio, los 217 filtros con Carácter y Calidez, Película, Tendencia y Looks, todas las herramientas menos Doble exposición y Pincel, efectos, piezas de Dream, Dream, Dream 2, Impreso 70 (sin cielo), recorte con el dedo, marcos (sin texto), fórmulas, favoritos, más usados, JPG y PNG.

## 0.43 (control «Luna» y fotos a pantalla completa al importar)
- **Control «Luna»** (Herramientas, `MoonFocus.swift`; en la edición, `moon` de 0 a 12 y `moonAt`): baja el brillo de la luna y le marca las manchas, solo dentro del disco. A 0 no toca nada.
  - Sin tocarlo (`moon` = nil) vale 8 con un filtro de VSCO y 0 sin filtro, en Dream, en Impreso y en los looks de película (`Edit.moonValue`). Al abrir la herramienta sin filtro se pone en 8; ✕ lo deja como estaba. En Dream e Impreso, solo si se toca.
  - **Tocar la luna** la señala cuando la app no la ve o coge otra cosa: `Moon.at` la mide en la foto a 2048 px, en cualquier fase (también pequeña, quemada o de día). Un círculo enseña un momento cuál ha cogido. El sitio va con la foto: no se copia al pegar una edición ni en las fórmulas.
  - **La cuenta** (`Moon.fit` y `numbers`): con la tabla de ese filtro y a su intensidad busca el brillo y el contraste del 12; de ahí al 0 el brillo baja a paso constante. `withGlow` mide el resplandor de las quemadas para que baje con la luna sin dejar cerco, y `develop` le devuelve el color del cielo.
  - **HDR:** con un filtro, la luna quemada subía a 2,2 veces el blanco (por eso se veía tan brillante). `mnDim` le quita el brillo extra; desde el 8, todo.
  - Encontrarla sola: además, redondez en 36 direcciones (`roundness`). Con más de 0,35 de relieve tiene que ser casi perfecta (una cara, no).
  - Probado en el Mac de GitHub con las 5 fotos de luna y los 217 filtros: sin tocar nada queda más clara que en la foto en 0 a 9 filtros (con el control a 0, en 112 a 181) y con las manchas igual o más marcadas. Mover el control, unos 12 ms por imagen. `Luna.swift` y `luna.py` dan lo mismo en 20 escenas.
  - En Android y PC desde la 0.5.
- **Importar, foto a pantalla completa** (`PhotoViewer.swift`): manteniéndola pulsada se abre y se queda abierta. Dos dedos o dos toques amplían, de lado pasa a la siguiente, hacia abajo o ✕ vuelve a la rejilla (que se coloca en la última vista), y se elige o se importa desde ahí. Al ampliar pide la foto grande. También al elegir una sola foto (capas, doble exposición): «Usar esta foto».

## 0.42 (la luna)
Los filtros la aclaraban hasta borrarle los mares. Va sola, sin botón, en iPhone, Android y PC.

- **Encontrarla** (`Luna.swift`, `motor/src/luna.rs`, `tools/procesador/luna.py`: la misma cuenta tres veces; si cambia una, las tres): un disco claro con relieve sobre cielo liso, en la foto a 768 px. Se busca una vez por foto.
- **Dejarla en su sitio** (`Moon.fit`): para la tabla de ESE filtro (con su Carácter y Calidez) calcula qué brillo y contraste necesita antes del filtro para no salir más clara que en la foto ni perder el relieve, y sin confundirse con el cielo. Lo aplica `develop` («LUNA»), solo dentro del disco y según la intensidad.
- No actúa en Dream, Impreso, looks de película ni doble exposición, ni con lunas crecientes, quemadas o de menos de un 0,75 % del lado largo de radio. Con un cielo muy claro corrige menos.
- Probado en el Mac de GitHub con el motor de la app: la ve en las 5 fotos de luna; de los 217 filtros, entre 0 y 11 la dejan más clara que en la foto y 2 le quitan más de la mitad del relieve. Corregidos por el camino: un cerco oscuro si la luna tenía resplandor y un letrero de Shibuya tomado por luna.
- `python3 tools/procesador/luna.py --escenas …` fabrica escenas de prueba con el mapa real de la luna, en varias fases (el mapa está en el paquete de npm `globe.gl`, `example/moon-landing-sites/lunar_surface.jpg`).
- Los Macs de GitHub a veces no aparecen en 15 minutos y el trabajo sale «failure» («not acquired by Runner»): no es un fallo de la app, se relanza.

## 0.41 (cuatro parches pedidos por el usuario)
Probados con números y con el código de los filtros en el procesador; el HDR en pantalla y el marco solo se pueden ver de verdad en un iPhone.

- **Marco de Ajustar** (`CropOverlay.changed`): al llegar a un borde el marco se paraba o saltaba atrás. Ahora se mueve primero de lado y luego en vertical, y resbala por el borde.
- **HDR, qué brilla** (`Develop.metal`, `lit`): el brillo fuerte es solo para lo que ya está quemado en la foto (sol, farolas). La luna con filtro subía +1,15 pasos; ahora +0,5, como el cielo.
- **HDR en pantalla** (`EditorModel.watchRoom`, `hdrK`): la pantalla no siempre puede dar todo el brillo extra, y lo que no cabía salía blanco (la luna quemada en la app y bien en Fotos). Ahora se mira el margen cuatro veces por segundo y se aplica solo la parte que cabe. No cambia el archivo guardado.
- **Máxima en HDR** (`hdrQuality`): de 0,82 a 0,95. Media y Alta, igual. El peso real no se ha podido medir (GitHub no daba Macs): workflow «Prueba de calidad al guardar».

## 0.40 (fallos conocidos)
Probado con fotos de verdad en el procesador y con el motor de la app en el Mac de GitHub. Dream no se ha tocado.

- **Pincel** (`BrushMask.stamp`): al rellenar un cielo en zigzag quedaban franjas de luz entre pasada y pasada, porque cada píxel se quedaba con la pasada más cercana. Ahora se suma lo que llega por lados opuestos (`Stroke.side`, 8 lados por píxel). Una pasada recta y repasar sobre lo mismo quedan igual que antes.
- **Impreso, pelo** (`hairLike`, `hairEdge`, `hairPut`): lo que es del color del fondo, cerca del borde y en trozos finos se quita de la máscara del sujeto y se pinta como fondo. No actúa si el sujeto y el fondo comparten color (`SkyFinder.shared`): camiseta blanca y cielo gris, cara con la misma luz que la pared.
- **Impreso, cielo** (`SkyFinder`): no baja al agua que lo refleja (`shore`: el corte está a la misma altura en casi todas las columnas); los claros de las nubes, los letreros y los cables con luz ya no se toman por lunas o estrellas (`finds`, `wires`, y `impMoon` para las estrellas).
- **Impreso, postes** (`impMove`, `pole`): de lo oscuro y fino con claro a los dos lados queda más foto quieta.
- **Impreso, grano** (`fxPaperGrain`): estirado sin aristas y con otro más fino encima cuando la salida es grande. En Dream 2 e Impreso va por el lado corto: igual en vertical que en apaisado.
- **Silueta en Dream 2** (`ghostPut`): sobre un fondo casi negro sale un poco de luz detrás. En Dream sigue como estaba.
- **Granos:** «Cámara desechable» más basta y con más color (solo al elegirla de nuevo). En la pieza Grano de Dream, Fino, Medio y Grueso ponen cada uno su tamaño (`setOption`); las fotos guardadas no cambian.

Sigue pendiente: entre las ramas de un árbol muy tupido el cielo se queda sin pintar.

## 0.39
Láminas, capturas en iPhone simulado y RAW vistos y bien. **Falta comprobar en el iPhone de verdad**: los toques (dos toques en el Estudio y al importar, mover una capa de foto con el dedo), la fluidez con muchas fotos y las capas en fotos de 48 MP.

- **Dream y Dream · sujeto nítido NO se tocan** (`fx:dream`, `fx:dream-sujeto`): al usuario le gustan como están y van los primeros de la lista.
- **Dream 2** (`fx:dream2`, `fx:dream2-sujeto`): look nuevo aparte, sacado de los 14 ejemplos del usuario; ocupa el hueco de los 11 antiguos. El usuario ha dicho que se quedan los dos. La foto se separa en luz cálida (farolas, atardecer, piel) y ambiente frío (cielo, sombras, gris); cada parte se desenfoca y se revela con la escala de color medida en los ejemplos (`D2_*` en el .metal) y las dos se suman como luz. `StyleFX.sense` mira la foto en pequeño: exposición, balance, desde dónde algo es cálido y cuánto levantar un ambiente muy oscuro.
  - Corregido al probarlo en fotos de verdad (23-12): la piel ya no sale azul (`d2Warm` mira también el color sin corregir), las luces quemadas toman el color de su alrededor (`burnt`), lo grande y claro no es una lámpara (`lamp`), y desenfoca un tercio menos. Desenfoque llega a 200 en Dream 2. `dream12.py` es el punto de partida y no lleva estos ajustes: manda el .metal.
- **Ruido** (`fxGrain`, 0 a 200; 100 = el del look) en Dream e Impreso. El Desenfoque ya bajaba a 0.
- **Fuera de la lista los 11 Dream antiguos** (`look:dream:…`). Siguen en `ui.json` para las fotos que los usan; si la foto abierta lleva uno, sale en «En esta foto».
- **Impreso:** `SkyFinder.discs` busca las lunas grandes por su borde redondo (aunque las cruce una rama o una nube), `dots` las pequeñas y las de día (apenas más claras que el cielo; sale de una foto del usuario), el núcleo quemado del sol va aparte y `moons` lo demás y `impSpeck` las estrellas; se apartan del cielo, se pinta y se vuelven a poner quietas, nítidas y con su halo (`impMoon`, `impFar`, `impJoin`). Las nubes tienen más relieve.
- **Capas** (`Layers.swift`, `LayersUI.swift`, kernel `capas`): tercera pestaña de Efectos. Hasta 4: otro preajuste, otra foto, fuga de luz o polvo. Van encima del resultado terminado, sin tocar el marco, y conservan el brillo del HDR. La doble exposición sigue aparte, antes del filtro. Las capas de antes de la 0.39 (escondidas) no reaparecen (`over`).
- **Guardar y compartir** (`SaveSheet.swift`): la misma hoja en el editor y en el Estudio, con una foto o varias; formato y calidad. Si se pide HDR y una foto no lo es, sale en JPG y se avisa.
- **Estudio:** dos toques abren el editor.
- **Importar** (`PhotoImport.swift`): pantalla propia con las fotos enteras. Pide permiso para ver las fotos; sin él, abre el selector de iOS.
- **Looks de cámara:** Polaroid, Instax, Desechable, Digicam 2000 y Lomo 400 rehechos. En `looks.json` los nuevos se llaman «… 2» con `t` = el nombre que se ve, y los de antes llevan `old`. Flash, Flash sucio y Flash noche, igual.
- **RAW** (`tools/raw/`, workflow «Prueba de RAW»): 29 archivos de repositorios de prueba de GitHub (raw.pixls.us no deja conectar). Encontró un fallo que ya estaba en la 0.38: iOS dice «TIFF» de los RAW de Nikon, Sony y Ricoh, y se abría su miniatura de 160 × 120 o nada. Ahora el tipo sale de los bytes (`RawSniffer`), y si Apple no conoce un RAW se usa el JPG grande que lleva dentro, avisando. Resultado: los 29 se abren y se exportan bien. 25 se revelan como RAW siempre; los 3 de Fuji, solo con el sistema de Apple más nuevo (macOS 26; en macOS 15 sale su JPG), y la Olympus TG-7 siempre con su JPG. Probar los RAW de uno en uno: con muchos seguidos el Mac de GitHub se queda sin memoria y salen en negro.

Qué mirar en las pruebas: capas con marco, memoria con fotos de 48 MP y capas, Dream e Impreso a tamaño completo y en HDR.

## 0.38
- **Galería 3x3** (`GalleryView`): `LazyVGrid` de 3 columnas, huecos 3:4 recortados por el centro, de lado a lado. Ajustes abajo a la izquierda y «R» abajo a la derecha. Foto elegida: oscurecida, con marco y ✓ (`selectedMark`).
- **Miniaturas a 720 px** (antes 480). Las antiguas se rehacen solas una vez (`sharpenOldThumbnails`), casi siempre desde la vista previa guardada.
- **«Más usados»** (`EditorPrefs.uses`): cuenta al guardar una foto con un filtro nuevo; la primera vez cuenta lo que ya hay en la galería. **Estrella** de favoritos junto a las pestañas (`favButton`), también en Dream.
- **Colores vivos (P3)** (`Develop.metal`, `wide`): el revelado y las tablas de VSCO siguen en sRGB; la parte del color que no cabe se guarda al principio y vuelve al final según cuánto color conserve la edición. No actúa con desenfoques de Dream ni en los looks nuevos. La base del HEIC HDR sale en P3 (`baseP3`).

## Looks nuevos (StyleFX.swift / StyleFX.metal / SkyFinder.swift)
Dream, Dream · sujeto nítido, Impreso 70 (normal, rosa y arcoíris). Se aplican después del revelado. Dream 2 es aparte (ver 0.39).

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
- `tools/looks/`: prototipos en Python y `prueba/main.swift`, que pasa fotos por el motor COMPLETO de la app, con todos los deslizadores, en el Mac de GitHub (workflow «Prueba de los looks», rama `dev`). Las láminas salen en el registro en base64, entre «LAMINA nombre.jpg» y LAMINA-FIN. Si el trabajo sale «cancelled» es que GitHub no tenía Macs libres: relanzarlo. Se pide en dos tipos de Mac; basta con que salga uno.
- `dream12.py` e `imp3.py`: los de la 0.39 (los arreglos de la 0.40 están solo en el .metal). `imp2.py` y `dream3.py` son de la 0.36.
- `tools/procesador/`: los sombreadores y el buscador de cielo de verdad, sin Mac (rápido; ver su LEEME). `tools/looks/escenas/`: escenas propias, varias con luna.
- Fotos de prueba: gratuitas de Pexels. Nunca las del usuario. Enseñar solo el resultado.

- `tools/color/`: mide los colores vivos con el motor de la app. `tools/pantallas/`: abre la app en un iPhone simulado y saca capturas. Las dos van en el workflow «Prueba de pantallas y colores», rama `dev`. `tools/raw/`: RAW de varias cámaras.

## Por comprobar en el iPhone (de la 0.37)
- Impreso 70 en atardeceres, fondos lisos y de noche; las 7 paletas del arcoíris.
- Silueta a 50 y a 100: ¿el pelo ya no da un salto? Paletas de Dream.
- HDR con Dream: ¿brillan bien las luces o demasiado?
- Peso del HDR en Media, Alta y Máxima. Poner grano y cambiar de filtro: ¿se mantiene?

## Pendientes
La lista completa y ordenada está en `PENDIENTES.md`, junto a este archivo. Aquí quedan los detalles técnicos.

- Filtros: KP5, KP7 y KU1 dan un salto al mover Carácter; hace falta la carta de VSCO con KP5 en Carácter 0 y +3 para saber si VSCO también lo hace.
- La rama `dev` de GitHub no se puede borrar desde Claude; la puede borrar el usuario en https://github.com/Pillopips/app-2-nativa/branches (no afecta).
- Símbolos del ejecutable: se quedan (decidido el 23-12-2026; quitarlos solo ahorraba 2,8 MB).
- Pincel para corregir el sujeto si la detección falla. Al usuario le parece complicar las cosas; de momento no.
- Lista antigua: revisar exportaciones de FA1, Carácter + Calidez, Intensidad 3/6, KA3X, Android/PC.

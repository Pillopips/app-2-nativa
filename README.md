# App 2.0 nativa – Editor de fotos

El mismo editor de siempre dentro de una app de verdad para **iPhone** y **Android**, con lo que la web no puede hacer:

- **Guardar en Fotos / Galería** lo que exportas.
- **HDR de verdad en iPhone**: guarda un HEIC con mapa de ganancia (el formato que entiende Fotos).
- **Elegir RAW (DNG ProRAW) original directamente de Fotos**, sin pasar por Archivos.

El editor vive en `web/`. Las apps (`ios/`, `android/`) son solo un contenedor pequeño; GitHub las compila solo.

## Cómo se compila
Cada vez que subes algo a este repositorio, GitHub Actions compila las dos apps (pestaña **Actions**):

| Workflow | Resultado (en «Artifacts», al final de la ejecución) |
|---|---|
| **Android (APK)** | `EditorFotos-apk` → `app-debug.apk` |
| **iOS (ipa sin firmar)** | `EditorFotos-ipa` → `EditorFotos.ipa` |

Si el de iOS falla, descarga el artefacto **registro-compilacion-ios** (o copia las últimas líneas del log) y pásaselo a Claude.

## Instalar en Android
Descarga `app-debug.apk` en el móvil, ábrelo y permite «instalar apps desconocidas». No caduca.

## Instalar en iPhone (gratis, sin Mac)
Hace falta tu PC con Windows y tu Apple ID normal. La app **caduca a los 7 días** y hay que renovarla (AltStore lo hace solo si el PC está encendido en la misma wifi).

Opción A – **Sideloadly** (la más sencilla): instálalo en el PC, conecta el iPhone por cable, arrastra `EditorFotos.ipa`, escribe tu Apple ID y pulsa *Start*. En el iPhone: Ajustes → General → VPN y gestión de dispositivos → confía en tu Apple ID.

Opción B – **AltStore** (renueva solo): altstore.io → instala AltServer en el PC → instala AltStore en el iPhone → desde AltStore, «+» y elige el `.ipa`.

## Actualizar el editor
Sube la nueva `editor-fotos-hdr.html` a la carpeta `web/` (sustituyendo la anterior). GitHub recompila las apps.

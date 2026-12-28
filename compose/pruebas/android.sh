# Abre la app en el Android simulado de GitHub, mide y saca capturas.
P=com.pillopips.editor2; mkdir -p cap; C() { sleep "$2"; adb exec-out screencap -p > /tmp/c.png; convert /tmp/c.png -resize 540x -quality 80 cap/$1.jpg 2>/dev/null || python3 -c "from PIL import Image;i=Image.open('/tmp/c.png').convert('RGB');i.thumbnail((540,1300));i.save('cap/$1.jpg',quality=80)"; }
adb shell settings put global hide_error_dialogs 1   # los avisos de «no responde» del propio simulador tapaban las capturas
adb install -r sal/emulador.apk; adb shell settings put global window_animation_scale 0
adb shell am start -W -n $P/.MainActivity; C estudio 6
adb push foto.jpg /data/local/tmp/foto.jpg; adb shell chmod 644 /data/local/tmp/foto.jpg; adb shell run-as $P mkdir -p files; adb shell "run-as $P cp /data/local/tmp/foto.jpg files/foto.jpg"
adb logcat -c; adb shell am force-stop $P; adb shell am start -W -n $P/.MainActivity --es prueba foto.jpg
for i in $(seq 1 70); do sleep 5; adb logcat -d -s System.out > /tmp/l.txt; grep -qE "EDITOR2-(FIN|FALLO)" /tmp/l.txt && break; done
sed -n '/EDITOR2/,$p' /tmp/l.txt > sal/medida.txt
C editor 25
B() { adb shell uiautomator dump /sdcard/u.xml >/dev/null 2>&1; adb shell cat /sdcard/u.xml | python3 -c "
import re,sys
t=sys.stdin.read()
for m in re.finditer(r'text=\"([^\"]*)\"[^>]*bounds=\"\[(\d+),(\d+)\]\[(\d+),(\d+)\]\"',t):
    if m[1]=='$1': print((int(m[2])+int(m[4]))//2,(int(m[3])+int(m[5]))//2); break"; }
T() { X=$(B "$1"); echo "tocar $1: $X"; [ -n "$X" ] && adb shell input tap $X; }
T AGA2; C filtro 6; T Efectos; sleep 2; T Dream; C efectos 6; T "Dream 2"; C dream2 10; T Herramientas; C herramientas 3; T Exposición; sleep 2; read X Y <<< "$(B Exposición)"; adb shell input swipe 400 $((Y-140)) 900 $((Y-140)) 6000 & C arrastrando 4; wait; C soltado 8; adb shell input keyevent 4; sleep 3; T Herramientas; sleep 2; T Bordes; C bordes 6; T Siguiente; C guardar 3
# capas, doble exposición y pincel (✕ = atrás, que además lo deshace)
at() { adb shell input keyevent 4; sleep 1; }; at; T Efectos; sleep 1; T Capas; C capas 3; T Añadir; C capa-hoja 3; T "Fuga de luz"; C capa-fuga 6; T Suave; sleep 2; T Contorno; C capa-fuga-otra 6; at; T Añadir; sleep 1; T "Filtro o efecto"; C capa-filtro 4; T AU5; C capa-filtro-au5 6; at
T Herramientas; sleep 1; read X Y <<< "$(B Exposición)"; T "Doble exposición"; C doble 3
# elegir la otra foto en la galería de Android
adb push compose/pruebas/luna.jpg /sdcard/Pictures/luna.jpg >/dev/null; adb shell content call --uri content://media --method scan_volume --arg external_primary >/dev/null; sleep 2; T "Añadir toma desde la galería"; C doble-galeria 6
F=$(adb shell uiautomator dump /sdcard/u.xml >/dev/null 2>&1; adb shell cat /sdcard/u.xml | python3 -c "
import re,sys
for m in re.finditer(r'content-desc=\"((?:Photo|Media|Foto)[^\"]*)\"[^>]*bounds=\"\[(\d+),(\d+)\]\[(\d+),(\d+)\]\"',sys.stdin.read()):
    print((int(m[2])+int(m[4]))//2,(int(m[3])+int(m[5]))//2); break"); echo "foto de la galería: $F"; [ -n "$F" ] && adb shell input tap $F; C doble-puesta 12; adb shell input swipe 500 700 700 800 600; C doble-movida 5; T Laboratorio; C doble-laboratorio 5; at; for i in 1 2 3 4 5 6 7 8 9; do [ -n "$(B "Sub y sobreexposición")" ] && break; adb shell input swipe 900 $Y 200 $Y 400; sleep 1; done
T "Sub y sobreexposición"; C pincel 3; for i in 1 2 3 4; do adb shell input swipe 250 $((500 + i * 60)) 850 $((500 + i * 60)) 700; done; C pincel-oscuro 6; T Sobreexponer; for i in 1 2 3; do adb shell input swipe 300 1000 800 1000 700; done; C pincel-claro 6; at; C pincel-deshecho 4
# el control «Luna», con una foto que tiene una: la ve sola, se toca otra cosa y se toca la luna
adb push compose/pruebas/luna.jpg /data/local/tmp/luna.jpg; adb shell chmod 644 /data/local/tmp/luna.jpg; adb shell "run-as $P cp /data/local/tmp/luna.jpg files/luna.jpg"
adb logcat -d > /tmp/antes.txt; adb logcat -c; adb shell am force-stop $P; adb shell am start -W -n $P/.MainActivity --es prueba luna.jpg
for i in $(seq 1 60); do sleep 5; adb logcat -d -s System.out | grep -qE "EDITOR2-(FIN|FALLO)" && break; done
sleep 25; T AGA2; sleep 6; T Herramientas; sleep 2; read X Y <<< "$(B Exposición)"; for i in 1 2 3 4; do [ -n "$(B Luna)" ] && break; adb shell input swipe 900 $Y 300 $Y 500; sleep 1; done; T Luna; C luna-control 4
read X Y <<< "$(B Resplandor)"; [ -n "$Y" ] || Y=1800; adb shell input swipe 600 $((Y-115)) 900 $((Y-115)) 1500; C luna-al-12 5; adb shell input swipe 420 $Y 700 $Y 1500; C luna-resplandor 5; adb shell input swipe 600 $((Y+115)) 800 $((Y+115)) 1500 & C luna-tamano 1; wait; sleep 3; adb shell input tap 540 1300; C luna-ahi-no 3; adb shell input tap 777 475 & C luna-tocada 1; C luna-tocada-2 0; wait
# un RAW: la app lo abre, se le suben las sombras y se guarda; después, el botón de Archivos
if [ -s raw.nef ]; then
adb push raw.nef /data/local/tmp/raw.nef; adb shell chmod 644 /data/local/tmp/raw.nef; adb shell "run-as $P cp /data/local/tmp/raw.nef files/raw.nef"
adb logcat -d >> /tmp/antes.txt; adb logcat -c; adb shell am force-stop $P; adb shell am start -W -n $P/.MainActivity --es prueba raw.nef
for i in $(seq 1 60); do sleep 5; adb logcat -d -s System.out > /tmp/l.txt; grep -qE "EDITOR2-(FIN|FALLO)" /tmp/l.txt && break; done; sed -n '/EDITOR2/,$p' /tmp/l.txt >> sal/medida.txt
C raw-editor 25; adb shell dumpsys meminfo $P | grep -E "TOTAL|Native Heap|Graphics" >> sal/medida.txt; T Herramientas; sleep 1; T Exposición; sleep 2; read X Y <<< "$(B Exposición)"; adb shell input swipe 540 $((Y-140)) 700 $((Y-140)) 1500; C raw-exposicion 8
adb logcat -d >> /tmp/antes.txt; adb shell am force-stop $P; adb shell am start -W -n $P/.MainActivity; C raw-estudio 12; T "Archivos y RAW"; C raw-archivos 5; at
fi
# elegir varias en el Estudio y guardarlas; historial y organizar
adb shell am force-stop $P; adb shell am start -W -n $P/.MainActivity; sleep 10; T Elegir; sleep 1; adb shell input tap 180 500; sleep 1; adb shell input tap 540 500; C varias-elegidas 2; T Guardar; C varias-hoja 3; T "Guardar en la galería"; C varias-guardando 2; sleep 40; C varias-guardadas 1; adb shell ls -la "/sdcard/Pictures/Editor\ 2/" >> sal/medida.txt
T Elegir; sleep 1; adb shell input tap 180 500; sleep 1; adb shell input tap 540 500; sleep 1; T Guardar; sleep 2; T Compartir; C varias-compartir 45; at; at; at
adb shell am force-stop $P; adb shell am start -W -n $P/.MainActivity; sleep 8; adb shell input tap 180 500; sleep 25; T Más; C mas 3; T Historial; C historial 3; at; T Más; sleep 1; T "Organizar barra de herramientas"; C organizar 3; read X Y <<< "$(B Contraste)"; adb shell input swipe 985 $Y 985 $((Y-380)) 2500 & C organizando 2; wait; C organizado 2
cat sal/medida.txt; (cat /tmp/antes.txt; adb logcat -d) | grep -vE 'androidemu' | grep -E "AndroidRuntime|FATAL|DEBUG  :|editor2|EDITOR2|GPU:" | tail -60

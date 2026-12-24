# Gasta y revela un carrete en el iPhone simulado y saca una captura de cada pantalla.
mkdir -p fotos sal; T=https://raw.githubusercontent.com/immich-app/test-assets/main/formats/raw
pip3 install --break-system-packages -q pillow 2>/dev/null || pip3 install -q pillow
python3 tools/looks/fotos_reales.py libres; echo
curl -sfL -o fotos/1.dng $T/Apple/iPhone_15_Pro/Apple_iPhone15_pro_jpegxl_linear_no_opcodes.dng; curl -sfL -o fotos/2.cr2 $T/Canon/EOS_70D.CR2
for x in 3:jersey 4:skate 5:rio 6:coche; do sips -s format jpeg -s formatOptions 95 libres/${x#*:}.png --out fotos/${x%%:*}.jpg > /dev/null; done
curl -sfL -o fotos/7.dng https://raw.githubusercontent.com/volam22/EE513-Project-2/HEAD/repro_data/IMG_5488.DNG
sips -s format jpeg -s formatOptions 95 libres/palmeras.png --out visor.jpg > /dev/null; ls -la fotos
B=com.pillopips.carrete; ID=$(xcrun simctl list devices available | grep -E "iPhone 1[67] Pro \(" | head -1 | grep -oE "[0-9A-F-]{36}")
xcrun simctl boot $ID; xcrun simctl bootstatus $ID -b > /dev/null; xcrun simctl spawn $ID defaults write "Apple Global Domain" AppleLanguages -array es; xcrun simctl spawn $ID defaults write "Apple Global Domain" AppleLocale es_ES; xcrun simctl install $ID build/Build/Products/Debug-iphonesimulator/Carrete.app; xcrun simctl privacy $ID grant camera $B || true
foto() { xcrun simctl io $ID screenshot /tmp/$1.png > /dev/null 2>&1; sips -s format jpeg -s formatOptions 82 --resampleWidth 780 /tmp/$1.png --out sal/$1.jpg > /dev/null; }
abre() { xcrun simctl terminate $ID $B 2>/dev/null; SIMCTL_CHILD_PRUEBA_FOTOS=$PWD/fotos SIMCTL_CHILD_PRUEBA_VISOR=$PWD/visor.jpg SIMCTL_CHILD_PRUEBA_MODO=$1 SIMCTL_CHILD_PRUEBA_ROLLOS=$2 SIMCTL_CHILD_PRUEBA_FOCAL=$3 SIMCTL_CHILD_PRUEBA_BLANCO=$4 xcrun simctl launch --stdout=$PWD/sal/$1.log --stderr=$PWD/sal/$1.err $ID $B; }
abre nada; sleep 8; foto 0-sin-carrete
abre nuevo; sleep 6; foto 1-nuevo
for b in foto viejo sol; do abre blancos "" "" $b; sleep 12; mv sal/blancos.log sal/blancos-$b.log; done; cp "$(xcrun simctl get_app_container $ID $B data)"/Documents/rollos/blanco-*.jpg sal/
abre gasta "portra400:reflex"; for i in $(seq 1 90); do sleep 10; if [ $i = 13 ]; then foto 4-revelando; fi; tail -1 sal/gasta.log | grep -q "7/7" && break; done; foto 4-final
abre copias; sleep 8; foto 5-copias
abre foto; sleep 8; foto 6-foto
abre camara "" 70; sleep 45; foto 2-camara
abre carretes; sleep 8; foto 3-carretes
abre objetivos "" 85; sleep 12; foto 7-objetivos
D=$(xcrun simctl get_app_container $ID $B data); n=0; for f in $(find "$D/Documents/rollos" -name "*.jpg" ! -name "*digital*" ! -name "*prueba*"); do n=$((n+1)); sips -s format jpeg -s formatOptions 85 --resampleHeightWidthMax 1800 "$f" --out sal/revelada-$n.jpg > /dev/null; [ $n = 1 ] && cp "$f" sal/entera.jpg; done
P=$(find "$D/Documents/rollos" -name "*prueba.jpg" | head -1); [ -n "$P" ] && cp "$P" sal/prueba.jpg
ls ~/Library/Logs/DiagnosticReports/ | grep -i carrete | head; for c in $(ls ~/Library/Logs/DiagnosticReports/Carrete* 2>/dev/null | head -2); do head -c 12000 "$c" > sal/$(basename "$c").txt; done
true

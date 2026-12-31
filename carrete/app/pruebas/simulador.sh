# Gasta y revela un carrete en el iPhone simulado y saca una captura de cada pantalla.
# Solo se lanza si cambia algo dentro de carrete/app: un cambio que solo toque notas no compila ni publica nada.
mkdir -p fotos sal; T=https://raw.githubusercontent.com/immich-app/test-assets/main/formats/raw
pip3 install --break-system-packages -q pillow 2>/dev/null || pip3 install -q pillow
python3 tools/looks/fotos_reales.py libres; echo
curl -sfL -o fotos/1.dng $T/Apple/iPhone_15_Pro/Apple_iPhone15_pro_jpegxl_linear_no_opcodes.dng; true
for x in 3:jersey a-flash:jersey c-sol:palmeras; do sips -s format jpeg -s formatOptions 95 libres/${x#*:}.png --out fotos/${x%%:*}.jpg > /dev/null; done
H=https://raw.githubusercontent.com/Seag011/ImageSharp.Heif/HEAD/tests/Heif.TestData.Sources/Zenodo      # un río lejano y una mosca a medio metro: el enfoque
curl -sfL -o fotos/5.heic $H/Forest-23219291/Samples/iPhone-15-18.6.2.heic; curl -sfL -o fotos/6.heic $H/Butterfly-14227327/Samples/iPhone-14-Pro-17.5.1.heic
curl -sfL -o fotos/7.dng https://raw.githubusercontent.com/volam22/EE513-Project-2/HEAD/repro_data/IMG_5488.DNG
curl -sfL -o fotos/b-redondo.heic $H/Interior-16595027/Samples/iPhone-14-Pro-Max-18.2.1.heic; curl -sfL -o fotos/d-medio.heic $H/Governance-23288215/Samples/iPhone-17-Pro-Max-26.5.1.heic      # día nublado; hecha con el 0,5; el nombre dice cómo se revela
git log -1 --format=%s | grep -q '\[zoom\]' && rm -f fotos/3.* fotos/7.* fotos/6.* fotos/c-*      # si solo cambia la cámara, basta con revelar tres
N=$(ls fotos | wc -l | tr -d ' ')
sips -s format jpeg -s formatOptions 95 libres/palmeras.png --out visor.jpg > /dev/null; ls -la fotos
B=com.pillopips.carrete; ID=$(xcrun simctl list devices available | grep -E "iPhone 1[67] Pro \(" | head -1 | grep -oE "[0-9A-F-]{36}")
xcrun simctl boot $ID; xcrun simctl bootstatus $ID -b > /dev/null; xcrun simctl spawn $ID defaults write "Apple Global Domain" AppleLanguages -array es; xcrun simctl spawn $ID defaults write "Apple Global Domain" AppleLocale es_ES; xcrun simctl install $ID build/Build/Products/Debug-iphonesimulator/Carrete.app; xcrun simctl privacy $ID grant camera $B || true; xcrun simctl privacy $ID grant photos-add $B || true; xcrun simctl privacy $ID grant photos $B; echo "permiso de Fotos: $?" > sal/permisos.txt
foto() { xcrun simctl io $ID screenshot /tmp/$1.png > /dev/null 2>&1; sips -s format jpeg -s formatOptions 82 --resampleWidth 780 /tmp/$1.png --out sal/$1.jpg > /dev/null; }
abre() { xcrun simctl terminate $ID $B 2>/dev/null; SIMCTL_CHILD_PRUEBA_FOTOS=$PWD/fotos SIMCTL_CHILD_PRUEBA_VISOR=$PWD/visor.jpg SIMCTL_CHILD_PRUEBA_MODO=$1 SIMCTL_CHILD_PRUEBA_ROLLOS=$2 SIMCTL_CHILD_PRUEBA_FOCAL=$3 SIMCTL_CHILD_PRUEBA_BLANCO=$4 SIMCTL_CHILD_PRUEBA_REDONDO=$5 SIMCTL_CHILD_PRUEBA_OPCIONES=${OPC:--} SIMCTL_CHILD_PRUEBA_VISTA=$VISTA SIMCTL_CHILD_PRUEBA_FOTOGRAMA=$CUAL SIMCTL_CHILD_PRUEBA_POSITIVO=$POSITIVO SIMCTL_CHILD_PRUEBA_PAPEL=$PAPEL SIMCTL_CHILD_PRUEBA_PELI=$PELI xcrun simctl launch --stdout=$PWD/sal/$1.log --stderr=$PWD/sal/$1.err $ID $B $ARGS; }
# «[repite testX]» en el mensaje: solo esa prueba, muchas veces, con el vigilante de Xcode y sin él, para saber de quién es un cierre
R=$(git log -1 --format=%s | sed -n 's/.*\[repite \([A-Za-z0-9]*\)\].*/\1/p')
if [ -n "$R" ]; then
  export TEST_RUNNER_SALIDA=$PWD/sal TEST_RUNNER_PRUEBA_VISOR=$PWD/visor.jpg TEST_RUNNER_PRUEBA_FOTOS=$PWD/fotos; E=carrete/app/Carrete.xcodeproj/xcshareddata/xcschemes/Carrete.xcscheme
  repite() { rm -f ~/Library/Logs/DiagnosticReports/Carrete*; perl -e 'alarm 1500; exec @ARGV' xcodebuild test -project carrete/app/Carrete.xcodeproj -scheme Carrete -configuration Debug -destination "platform=iOS Simulator,id=$ID" -derivedDataPath build ARCHS=arm64 CODE_SIGNING_ALLOWED=NO -only-testing:CarreteUI/Zoom/$R -test-iterations $2 > rep.log 2>&1; { echo "== $1"; grep -E "passed|failed|error: " rep.log | cut -c1-200; } >> sal/repite.txt; for c in ~/Library/Logs/DiagnosticReports/Carrete*; do [ -f "$c" ] && python3 carrete/app/pruebas/cierre.py "$c" >> sal/repite.txt; done; }
  repite "con el vigilante de Xcode" 8; sed -i '' 's/<TestAction/<TestAction disablePerformanceAntipatternChecker = "YES"/' $E; grep -c disablePerformance $E >> sal/repite.txt; repite "sin el vigilante" 14; exit 0
fi
# «[album]»: solo lo de guardar en Fotos, con tres fotos
if git log -1 --format=%s | grep -q '\[album\]'; then
  rm -f fotos/3.* fotos/7.* fotos/6.* fotos/c-* fotos/b-* fotos/d-*; N=$(ls fotos | wc -l | tr -d ' '); ls fotos; abre gasta "portra400:compacta"; for i in $(seq 1 60); do sleep 10; tail -1 sal/gasta.log | grep -q "$N/$N" && break; done
  TEST_RUNNER_SALIDA=$PWD/sal TEST_RUNNER_PRUEBA_VISOR=$PWD/visor.jpg TEST_RUNNER_PRUEBA_FOTOS=$PWD/fotos perl -e 'alarm 600; exec @ARGV' xcodebuild test -project carrete/app/Carrete.xcodeproj -scheme Carrete -configuration Debug -destination "platform=iOS Simulator,id=$ID" -derivedDataPath build ARCHS=arm64 CODE_SIGNING_ALLOWED=NO -only-testing:CarreteUI/Zoom/testAlbum -only-testing:CarreteUI/Zoom/testPapel -only-testing:CarreteUI/Zoom/testOpciones > zoom.log 2>&1; grep -E "ZOOM|error|Test Case|TEST" zoom.log | cut -c1-260 > sal/zoom.txt; exit 0
fi
abre nada; sleep 8; foto 0-sin-carrete
abre nuevo; sleep 6; foto 1-nuevo
abre gasta "portra400:reflex"; for i in $(seq 1 120); do sleep 10; if [ $i = 13 ]; then foto 4-revelando; fi; tail -1 sal/gasta.log | grep -q "$N/$N" && break; done; foto 4-final
abre copias; sleep 8; foto 5-copias
abre foto; sleep 8; foto 6-foto
abre camara "" 70; sleep 45; foto 2-camara
abre carretes; sleep 8; foto 3-carretes
abre opciones; sleep 8; foto 13-opciones
abre objetivos "" 60; sleep 12; foto 7-objetivos
abre objetivos "" 13; sleep 12; foto 14-medio
abre objetivos "" 13 "" 1; sleep 12; foto 15-redondo
abre original; for i in $(seq 1 30); do sleep 4; grep -q "ORIGINALES LISTAS" sal/original.log && break; done
abre reflejos; sleep 9; foto 16-reflejos; sleep 9; foto 17-rehaciendo; for i in $(seq 1 40); do sleep 5; grep -q "REFLEJOS QUITADOS" sal/reflejos.log && break; done; sleep 2; foto 18-sin-reflejos
abre cuarto; for i in $(seq 1 60); do sleep 3; grep -q "CUARTO LISTO" sal/cuarto.log && break; done
abre grano "ektachromep1600,scotch1000,recording2475"; for i in $(seq 1 150); do sleep 5; grep -q "GRANO LISTO" sal/grano.log && break; done
for p in recording2475 ektachromep1600 scotch1000; do ARGS="-peli $p" abre nuevo; sleep 6; foto 26-nuevo-$p; done
OPC=completo VISTA=tiras abre copias; sleep 12; foto 24-tiras; for c in 0 1 2 3; do OPC=completo VISTA=tiras CUAL=$c POSITIVO=1 abre copias; sleep 10; foto 24-positivo-$c; done
 OPC=completo VISTA=hoja abre copias; sleep 12; foto 24-hoja
abre luz; for i in $(seq 1 60); do sleep 4; grep -q "LUZ HECHA" sal/luz.log && break; done; sleep 3; foto 24-luz-y-papel
for p in gold200 velvia50 cinestill800t lomochromepurple ektachromep1600 scotch1000 recording2475; do OPC=visor PELI=$p abre objetivos "" 24; sleep 9; foto 25-visor-$p; done; OPC=visor PELI=gold200 abre objetivos "" 13 "" 1; sleep 10; foto 25-visor-redondo
D=$(xcrun simctl get_app_container $ID $B data); for f in "$D"/Documents/rollos/*.jpg; do sips -s format jpeg -s formatOptions 80 --resampleHeightWidthMax 1400 "$f" --out sal/$(basename "$f") > /dev/null; done; n=0; for f in $(find "$D/Documents/rollos" -mindepth 2 -name "*.jpg" ! -name "*digital*" ! -name "*prueba*" ! -name "*.*.jpg" ! -name "hoja*"); do n=$((n+1)); sips -s format jpeg -s formatOptions 85 --resampleHeightWidthMax 1800 "$f" --out sal/revelada-$n.jpg > /dev/null; [ $n = 1 ] && cp "$f" sal/entera.jpg; done
H=$(find "$D/Documents/rollos" -name "hoja-*.jpg" | head -1); [ -n "$H" ] && cp "$H" sal/hoja-entera.jpg; k=$(ls "$D"/Documents/rollos/*/*.kodak_2393.jpg | head -1); k=${k%.kodak_2393.jpg}; for x in kodak_portra fuji_crystal kodak_premier kodak_2393 negativo tintes; do [ -f "$k.$x.jpg" ] && sips -s format jpeg -s formatOptions 85 --resampleHeightWidthMax 1500 "$k.$x.jpg" --out sal/papel-$x.jpg > /dev/null; done; [ -f "$k.jpg" ] && sips -s format jpeg -s formatOptions 85 --resampleHeightWidthMax 1500 "$k.jpg" --out sal/papel-sin.jpg > /dev/null; du -sh "$D/Documents/rollos" > sal/peso.txt
P=$(find "$D/Documents/rollos" -name "*prueba.jpg" | head -1); [ -n "$P" ] && cp "$P" sal/prueba.jpg
TEST_RUNNER_SALIDA=$PWD/sal TEST_RUNNER_PRUEBA_VISOR=$PWD/visor.jpg TEST_RUNNER_PRUEBA_FOTOS=$PWD/fotos perl -e 'alarm 1500; exec @ARGV' xcodebuild test -project carrete/app/Carrete.xcodeproj -scheme Carrete -configuration Debug -destination "platform=iOS Simulator,id=$ID" -derivedDataPath build ARCHS=arm64 CODE_SIGNING_ALLOWED=NO > zoom.log 2>&1; grep -E "ZOOM|error|Test Case|TEST" zoom.log | cut -c1-260 > sal/zoom.txt; tail -c 6000 zoom.log > sal/zoom.log
ls ~/Library/Logs/DiagnosticReports/ | grep -i carrete | head; for c in $(ls ~/Library/Logs/DiagnosticReports/Carrete* 2>/dev/null | head -2); do head -c 12000 "$c" > sal/$(basename "$c").txt; done
true

# La actualización desde dentro, como la haría una persona: abre la app instalada, pulsa «Actualizar» con el ratón y mira qué queda.
#   actualizar.ps1            la de este código pasa a una de mentira (99.0.0) que sirve actualizar.py, con y sin fallos
#   actualizar.ps1 -Publicada  una vieja de mentira (0.0.1) pasa a la que esté publicada, por el camino de verdad (GitHub)
param([switch]$Publicada)
Add-Type -AssemblyName System.Windows.Forms, System.Drawing; New-Item -ItemType Directory -Force cap | Out-Null
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class A { [StructLayout(LayoutKind.Sequential)] public struct R { public int L; public int T; public int D; public int B; }
  [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr h, out R r); [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h, ref R r); [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y); [DllImport("user32.dll")] public static extern void mouse_event(uint f, int x, int y, int d, int e); [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h); }
"@
try { Set-DisplayResolution -Width 1920 -Height 1080 -Force } catch { }
$dir = "$env:LOCALAPPDATA\Editor 2"; $datos = "$env:LOCALAPPDATA\Editor 2 datos"; $log = "$PWD\fases.txt"; $script:n = 0; $script:mal = @()
$env:SKIKO_RENDER_API = "SOFTWARE"; $env:EDITOR2_CARPETA = $null; $env:EDITOR2_PRUEBA = $null
function Captura($t) { $b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $i = New-Object System.Drawing.Bitmap $b.Width, $b.Height; [System.Drawing.Graphics]::FromImage($i).CopyFromScreen(0, 0, 0, 0, $i.Size); $script:n++; $i.Save("$PWD\cap\actualizar-$('{0:d2}' -f $script:n)-$t.jpg", [System.Drawing.Imaging.ImageFormat]::Jpeg) }
function Version { $c = "$dir\app\Editor 2.cfg"; if (Test-Path $c) { (Select-String -Path $c -Pattern 'app-version=(.*)').Matches[0].Groups[1].Value } else { "nada" } }
function Entrada { (Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\{8C1E5A0B-2C0D-4E57-9C3F-6B1C7F0E2A52}_is1" -ErrorAction SilentlyContinue).DisplayVersion }
function App { Get-Process "Editor 2" -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowTitle -eq "Editor 2" } | Select-Object -First 1 }
function Mira($bien, $t) { if ($bien) { "    bien: $t" } else { "    MAL: $t"; $script:mal += $t } }
function Fases { if (Test-Path $log) { @(Get-Content $log -Encoding utf8) } else { @() } }
# espera a que la app apunte una fase (a partir de la línea $desde)
function Espera($f, $s, $desde = 0) { for ($k = 0; $k -lt $s * 4; $k++) { if (Fases | Select-Object -Skip $desde | Where-Object { $_ -like "$f*" }) { return $true }; Start-Sleep -Milliseconds 250 }; $false }
function Abre($json, $exe, $foto) { Remove-Item $log -ErrorAction SilentlyContinue; $env:EDITOR2_ACTUALIZA = "$json|$exe|$log"; if ($foto) { Start-Process -FilePath "$dir\Editor 2.exe" -ArgumentList "`"$foto`"" } else { Start-Process -FilePath "$dir\Editor 2.exe" }; for ($k = 0; $k -lt 60 -and -not (App); $k++) { Start-Sleep 1 }; Start-Sleep 3 }
function Cierra { $a = App; if ($a) { [void]$a.CloseMainWindow() }; for ($k = 0; $k -lt 40 -and (Get-Process "Editor 2" -ErrorAction SilentlyContinue); $k++) { Start-Sleep -Milliseconds 500 }; Get-Process "Editor 2" -ErrorAction SilentlyContinue | Stop-Process -Force }
# el botón blanco del aviso, contando desde la esquina de abajo a la derecha
function Pulsa { $h = (App).MainWindowHandle; [void][A]::SetForegroundWindow($h); $r = New-Object A+R; [void][A]::GetClientRect($h, [ref]$r); $o = New-Object A+R; [void][A]::ClientToScreen($h, [ref]$o); [void][A]::SetCursorPos($o.L + $r.D - 79, $o.T + $r.B - 49); Start-Sleep -Milliseconds 400; [A]::mouse_event(2, 0, 0, 0, 0); Start-Sleep -Milliseconds 60; [A]::mouse_event(4, 0, 0, 0, 0) }
function Pon($exe) { $p = Start-Process -FilePath $exe -ArgumentList "/VERYSILENT", "/SUPPRESSMSGBOXES", "/ACTUALIZA=no" -PassThru; [void]$p.WaitForExit(240000); Start-Sleep 5; for ($k = 0; $k -lt 30 -and -not (App); $k++) { Start-Sleep 1 }; Start-Sleep 5; Cierra; "    puesta: $(Version)" }
# lo del usuario, sin lo que cambia solo por abrir la app
function Suyo { $e = "$datos\estudio"; $j = Get-Content "$e\indice.json" -Raw -Encoding utf8 | ConvertFrom-Json; $fs = $j.fotos | Where-Object { $_.nombre -ne "a-medias.jpg" } | Sort-Object id
  @("carpetas $($j.carpetas -join ',')"; $fs | ForEach-Object { "$($_.nombre) [$($_.carpeta)] $($_.edicion) $((Get-FileHash "$e\$($_.id).orig").Hash)" }; "ajustes $((Get-FileHash "$e\preferencias.json").Hash)") -join "`n" }
function Rastros { Get-ChildItem $dir -Name | Where-Object { $_ -in "nueva", "anterior" } }

if ($Publicada) {
  "--- por el camino de verdad: de la 0.0.1 a la publicada"; $hay = (Invoke-RestMethod "https://github.com/Pillopips/app-2-nativa/releases/download/android-pc-latest/Editor2-Windows.json?$(Get-Random)"); if ($hay -isnot [string] -and $hay.version) { $v = $hay.version } else { $v = ([System.Text.Encoding]::UTF8.GetString([byte[]]$hay) | ConvertFrom-Json).version }
  Pon "viejo\Editor2-Windows.exe"; $env:EDITOR2_ACTUALIZA = $null; Start-Process -FilePath "$dir\Editor 2.exe"; for ($k = 0; $k -lt 60 -and -not (App); $k++) { Start-Sleep 1 }; Start-Sleep 25; Captura "publicada-aviso"; Pulsa
  for ($k = 0; $k -lt 240 -and (Version) -ne $v; $k++) { Start-Sleep 1 }; for ($k = 0; $k -lt 60 -and -not (App); $k++) { Start-Sleep 1 }; Start-Sleep 6; Captura "publicada-despues"
  Mira ((Version) -eq $v) "queda la publicada ($v): $(Version)"; Mira ([bool](App)) "se ha abierto sola"; Cierra
  if ($script:mal) { exit 1 }; "ACTUALIZAR bien"; exit 0
}

$mia = (Select-String -Path compose\app\build.gradle.kts -Pattern '^val ver = "(.*)"').Matches[0].Groups[1].Value
$srv = Start-Process python -ArgumentList "compose\pruebas\actualizar.py", "siguiente\Editor2-Windows.exe", "99.0.0", "8099" -PassThru -NoNewWindow -RedirectStandardOutput servidor.txt -RedirectStandardError servidor-err.txt
$u = "http://127.0.0.1:8099"; Pon "sal\Editor2-Windows.exe"; Mira ((Version) -eq $mia) "instalada la $mia"

"--- fotos con edición, carpeta, favorito y orden"
$f = @(Get-ChildItem fotos\*.png | Select-Object -First 4 | ForEach-Object { $_.FullName }); if ($f.Count -lt 2) { Copy-Item foto.jpg otra.jpg; $f = @("$PWD\foto.jpg", "$PWD\otra.jpg") }
Remove-Item $datos -Recurse -Force -ErrorAction SilentlyContinue; $env:EDITOR2_ACTUALIZA = "http://127.0.0.1:9/no|x|$log"
Start-Process -FilePath "$dir\Editor 2.exe" -ArgumentList (($f | ForEach-Object { "`"$_`"" }) -join ' '); Start-Sleep 25; Cierra
$i = "$datos\estudio\indice.json"; $j = Get-Content $i -Raw -Encoding utf8 | ConvertFrom-Json; $j.carpetas = @("Viajes"); $j.fotos[0].edicion = '{"values":{"exposure":0.3,"contrast":1.5},"filterId":"Agfa AU1"}'; $j.fotos[0] | Add-Member carpeta "Viajes" -Force; [IO.File]::WriteAllText($i, ($j | ConvertTo-Json -Depth 9 -Compress))
$q = "$datos\estudio\preferencias.json"; $j = Get-Content $q -Raw -Encoding utf8 | ConvertFrom-Json; $j.favoritos = @("Agfa AU1"); $j.orden = "nombre"; $j.tam = 230; [IO.File]::WriteAllText($q, ($j | ConvertTo-Json -Depth 9 -Compress))

# una pasada, para que la app lo guarde todo a su manera antes de compararlo
Copy-Item $f[1] primera.png; Abre "http://127.0.0.1:9/no.json" "x" "$PWD\primera.png"; Start-Sleep 12; Cierra

"--- sin internet: se abre igual y no dice nada"
Abre "http://127.0.0.1:9/no.json" "x"; Start-Sleep 12; Captura "sin-internet"; Mira ([bool](App)) "se abre"; Mira ((Fases).Count -eq 0) "no enseña ningún aviso"; Cierra; $antes = Suyo; $antes

"--- la huella no coincide"
Abre "$u/mala.json" "$u/ok.exe"; Mira (Espera "HAY" 30) "avisa de la nueva"; Start-Sleep 1; Captura "aviso"; Pulsa; Start-Sleep 2; Captura "descargando"; Mira (Espera "FALLO" 60) "lo dice"; Start-Sleep 1; Captura "mala"
Mira ((Version) -eq $mia -and [bool](App)) "sigue la $(Version), abierta"; Mira (-not (Get-ChildItem "$datos\actualizacion\*.exe")) "borra la descarga"

"--- la descarga se corta (y luego «Volver a intentarlo» desde el mismo aviso)"
Cierra; Abre "$u/ok.json" "$u/corta.exe"; [void](Espera "HAY" 30); Start-Sleep 1; Pulsa; Mira (Espera "FALLO" 60) "lo dice"; Start-Sleep 1; Captura "cortada"; $k = (Fases).Count; Pulsa; Mira (Espera "BAJA" 10 $k) "se puede volver a intentar"; Mira (Espera "FALLO" 60 $k) "y lo vuelve a decir"
Mira ((Version) -eq $mia -and [bool](App)) "sigue la $(Version), abierta"; Cierra

"--- Windows no deja cambiar los archivos (otro programa los tiene cogidos)"
$cogido = [IO.File]::Open("$dir\runtime\lib\modules", "Open", "Read", "ReadWrite"); Abre "$u/ok.json" "$u/ok.exe"; [void](Espera "HAY" 30); Start-Sleep 1; Pulsa
Mira (Espera "INSTALA" 60) "llega a instalar"; Start-Sleep 3; Captura "instalando"; Mira (Espera "FALLO" 200) "al volver a abrirse lo dice"; Start-Sleep 3; Captura "cogido"; $cogido.Close()
Mira ((Version) -eq $mia -and (Entrada) -eq $mia -and [bool](App)) "sigue la $(Version) (en la lista de programas, $(Entrada)), abierta"; Mira (-not (Rastros)) "sin restos: $(Rastros)"; Cierra; Mira ((Suyo) -eq $antes) "fotos, ediciones y ajustes, iguales"

"--- se corta la luz mientras se prepara: se para el instalador a la mitad"
Abre "$u/ok.json" "$u/ok.exe"; [void](Espera "HAY" 30); Start-Sleep 1; Pulsa; [void](Espera "INSTALA" 60); for ($k = 0; $k -lt 100 -and -not (Test-Path "$dir\nueva\runtime"); $k++) { Start-Sleep -Milliseconds 100 }; Get-Process "Editor2-99*" -ErrorAction SilentlyContinue | Stop-Process -Force
Mira (Test-Path "$dir\nueva") "estaba a medias"; Mira (Espera "FALLO" 60) "lo dice"; Cierra; Abre "http://127.0.0.1:9/no.json" "x"; Mira ((Version) -eq $mia -and [bool](App)) "la $(Version) se abre igual"; Cierra

"--- la buena, con una foto a medias en el editor"
Copy-Item $(if (Test-Path foto.jpg) { "foto.jpg" } else { $f[0] }) a-medias.jpg; Abre "$u/ok.json" "$u/ok.exe" "$PWD\a-medias.jpg"; Mira (Espera "HAY" 40) "avisa"; Start-Sleep 12; Captura "buena-aviso-en-el-editor"; $viejo = (App).Id; $t0 = Get-Date; Pulsa; [void](Espera "INSTALA" 60); $t1 = Get-Date
Start-Sleep 1; Captura "buena-instalando"; for ($k = 0; $k -lt 600 -and (App) -and (App).Id -eq $viejo; $k++) { Start-Sleep -Milliseconds 200 }; $t2 = Get-Date; Mira (Espera "HECHO" 120) "se vuelve a abrir y dice que ya está"; $t3 = Get-Date; Start-Sleep 2; Captura "buena-hecho"
"    descargar y comprobar $([int]($t1 - $t0).TotalSeconds) s · preparar con la app abierta $([int]($t2 - $t1).TotalSeconds) s · cerrada $([int]($t3 - $t2).TotalSeconds) s"
Mira ((Version) -eq "99.0.0" -and (Entrada) -eq "99.0.0") "queda la $(Version) (en la lista de programas, $(Entrada))"; Mira (-not (Rastros)) "sin restos: $(Rastros)"
$x = Get-ChildItem "$datos\actualizacion\*.exe" | Select-Object -First 1; if ($x) { $m = Get-Item $x.FullName -Stream * | Where-Object Stream -ne ':$DATA'; Mira (-not $m) "lo descargado no lleva la marca de «viene de internet»: $($m.Stream)" }
Mira (-not (Get-Item "$dir\Editor 2.exe" -Stream * | Where-Object Stream -ne ':$DATA')) "la app instalada tampoco"
Cierra; Mira ((Suyo) -eq $antes) "fotos, ediciones y ajustes, iguales"; if ((Suyo) -ne $antes) { Suyo }
Mira ([bool]((Get-Content $i -Raw -Encoding utf8 | ConvertFrom-Json).fotos | Where-Object nombre -eq "a-medias.jpg")) "la foto que estaba abierta sigue en el Estudio"
Abre "$u/ok.json" "$u/ok.exe"; Start-Sleep 8; Mira (-not (Fases | Where-Object { $_ -like "HAY*" })) "ya no avisa"; Captura "despues"; Cierra

"--- la descarga de verdad, desde GitHub (la que esté publicada ahora)"
$r = Invoke-RestMethod "https://api.github.com/repos/Pillopips/app-2-nativa/releases/tags/android-pc-latest" -Headers @{ Authorization = "Bearer $env:GH_TOKEN" }; $a = $r.assets | Where-Object name -eq "Editor2-Windows.exe"
New-Item -ItemType Directory -Force web | Out-Null; [IO.File]::WriteAllText("$PWD\web\github.json", (@{ version = "99.1.0"; bytes = $a.size; sha256 = $a.digest.Replace("sha256:", "") } | ConvertTo-Json)); $s2 = Start-Process python -ArgumentList "-m", "http.server", "8098", "-d", "web" -PassThru -WindowStyle Hidden
Start-Sleep 2; Abre "http://127.0.0.1:8098/github.json" $a.browser_download_url; Mira (Espera "HAY" 30) "avisa"; Start-Sleep 1; Pulsa; Mira (Espera "INSTALA" 180) "baja de GitHub y la huella coincide"; Start-Sleep 60; Captura "de-github"; "    queda la $(Version)"; Mira ((Version) -ne "99.0.0") "la ha cambiado"; Cierra

"--- desinstalar no toca las fotos"
Pon "sal\Editor2-Windows.exe"; $p = Start-Process -FilePath "$dir\unins000.exe" -ArgumentList "/VERYSILENT" -PassThru; for ($k = 0; $k -lt 60 -and (Test-Path $dir); $k++) { Start-Sleep 1 }; Mira (-not (Test-Path $dir)) "la app se quita entera: $(Get-ChildItem $dir -ErrorAction SilentlyContinue -Name)"; Mira (Test-Path $i) "las fotos se quedan"
"lo que se le ha enviado al servidor:"; Get-Content servidor.txt | Sort-Object -Unique; Get-Content servidor-err.txt | Select-Object -Last 5
Stop-Process -Id $srv.Id, $s2.Id -Force -ErrorAction SilentlyContinue; Get-ChildItem "$datos\actualizacion\instalador.log" -ErrorAction SilentlyContinue | Get-Content | Select-String "No se|mover|Exception|error" | Select-Object -Last 8
if ($script:mal) { $script:mal | ForEach-Object { "FALLO al actualizar: $_" }; exit 1 } else { "ACTUALIZAR bien" }

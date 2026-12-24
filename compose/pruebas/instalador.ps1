# Abre los instaladores como con un doble clic, mira qué versión queda puesta y si la foto a medias se guarda al cerrar la app sola.
Add-Type -AssemblyName System.Windows.Forms, System.Drawing; New-Item -ItemType Directory -Force cap | Out-Null
$dir = "$env:LOCALAPPDATA\Editor 2"; $script:n = 0; $mal = @(); $env:SKIKO_RENDER_API = "SOFTWARE"; $env:EDITOR2_CARPETA = $null; $env:EDITOR2_PRUEBA = $null
$quiero = (Select-String -Path compose\app\build.gradle.kts -Pattern 'val ver = "(.*)"').Matches[0].Groups[1].Value
function Captura($t) { $b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $i = New-Object System.Drawing.Bitmap $b.Width, $b.Height; [System.Drawing.Graphics]::FromImage($i).CopyFromScreen(0, 0, 0, 0, $i.Size); $script:n++; $i.Save("$PWD\cap\instalador-$('{0:d2}' -f $script:n)-$t.jpg", [System.Drawing.Imaging.ImageFormat]::Jpeg) }
function Version { $c = "$dir\app\Editor 2.cfg"; if (Test-Path $c) { (Select-String -Path $c -Pattern 'app-version=(.*)').Matches[0].Groups[1].Value } else { "nada" } }
function App { Get-Process | Where-Object { $_.MainWindowTitle -eq "Editor 2" -and $_.ProcessName -eq "Editor 2" } }
function Entradas { Get-ChildItem HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall, HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall -ErrorAction SilentlyContinue | Get-ItemProperty | Where-Object { $_.DisplayName -eq "Editor 2" } | ForEach-Object { "$($_.DisplayVersion)" } }
function Instala($t, [int]$avisos) {
  "--- $t"; $p = Start-Process -FilePath (Resolve-Path "sal\Editor2-Windows.exe") -PassThru; $w = New-Object -ComObject WScript.Shell; Start-Sleep 4; Captura "$t-a"
  for ($k = 0; $k -lt $avisos; $k++) { [void]$w.AppActivate("Instalar"); [System.Windows.Forms.SendKeys]::SendWait("{ENTER}"); Start-Sleep 5; Captura "$t-b" }
  for ($k = 0; $k -lt 60 -and (Version) -ne $quiero; $k++) { Start-Sleep 1 }; Start-Sleep 8; Captura "$t-final"
  [System.Windows.Forms.SendKeys]::SendWait("{ENTER}"); for ($k = 0; $k -lt 20 -and -not (App); $k++) { Start-Sleep 1 }; Start-Sleep 4; Captura "$t-abierta"
  "    instalada: $(Version) · en la lista de programas: $(@(Entradas) -join ', ') · se ha abierto sola: $([bool](App)) · instalador cerrado: $($p.HasExited)"
  if ((Version) -ne $quiero) { $script:mal += "$t deja la $(Version)" }; if (@(Entradas).Count -ne 1) { $script:mal += "$t deja $(@(Entradas).Count) entradas" }; if (-not (App)) { $script:mal += "$t no abre la app" }
}
"--- la publicada"; $p = Start-Process -FilePath (Resolve-Path "anterior\Editor2-Windows.exe") -ArgumentList $(if ((Get-Item anterior\Editor2-Windows.exe).VersionInfo.FileDescription -like "*Setup*") { "/SILENT" } else { " " }) -PassThru; for ($k = 0; $k -lt 40 -and -not $p.HasExited; $k++) { Start-Sleep 1 }; Start-Sleep 3; "    instalada: $(Version)"
# con la app abierta y una foto en el editor
$f = (Get-ChildItem fotos\*.png | Select-Object -First 1).FullName; if (-not $f) { $f = "$PWD\foto.jpg" }
Start-Process -FilePath "$dir\Editor 2.exe" -ArgumentList "`"$f`""; Start-Sleep 25; Captura "app-de-antes"
Instala "1-encima-con-la-app-abierta" 1
$i = "$env:LOCALAPPDATA\Editor 2 datos\estudio\indice.json"; "    fotos guardadas: $(if (Test-Path $i) { (Get-Content $i -Raw | ConvertFrom-Json).fotos.Count } else { 'ninguna' })"
Instala "2-la-misma-con-la-app-abierta" 1
Get-Process "Editor 2" -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
Instala "3-la-misma-otra-vez" 0
Get-ChildItem "$env:USERPROFILE\Desktop", "$env:APPDATA\Microsoft\Windows\Start Menu\Programs" -Recurse -Filter "Editor*" -ErrorAction SilentlyContinue | ForEach-Object { "acceso directo: $($_.FullName)" }
Get-Process "Editor 2" -ErrorAction SilentlyContinue | Stop-Process -Force
if ($mal) { $mal | ForEach-Object { "FALLO del instalador: $_" }; exit 1 } else { "INSTALADOR bien" }

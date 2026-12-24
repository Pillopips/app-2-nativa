# Abre los instaladores como con un doble clic, mira qué versión queda puesta y si la foto a medias se guarda al cerrar la app sola.
Add-Type -AssemblyName System.Windows.Forms, System.Drawing, UIAutomationClient, UIAutomationTypes; New-Item -ItemType Directory -Force cap | Out-Null
$dir = "$env:LOCALAPPDATA\Editor 2"; $script:n = 0; $mal = @(); $env:SKIKO_RENDER_API = "SOFTWARE"; $env:EDITOR2_CARPETA = $null; $env:EDITOR2_PRUEBA = $null
$quiero = (Select-String -Path compose\app\build.gradle.kts -Pattern 'val ver = "(.*)"').Matches[0].Groups[1].Value
function Captura($t) { $b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $i = New-Object System.Drawing.Bitmap $b.Width, $b.Height; [System.Drawing.Graphics]::FromImage($i).CopyFromScreen(0, 0, 0, 0, $i.Size); $script:n++; $i.Save("$PWD\cap\instalador-$('{0:d2}' -f $script:n)-$t.jpg", [System.Drawing.Imaging.ImageFormat]::Jpeg) }
function Version { $c = "$dir\app\Editor 2.cfg"; if (Test-Path $c) { (Select-String -Path $c -Pattern 'app-version=(.*)').Matches[0].Groups[1].Value } else { "nada" } }
function App { Get-Process | Where-Object { $_.MainWindowTitle -eq "Editor 2" -and $_.ProcessName -eq "Editor 2" } }
function Entradas { Get-ChildItem HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall, HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall -ErrorAction SilentlyContinue | Get-ItemProperty | Where-Object { $_.DisplayName -eq "Editor 2" } | ForEach-Object { "$($_.DisplayVersion)" } }
# Va pulsando lo que pide el instalador, como una persona: «Instalar», el aviso de que la app está abierta y «Finalizar».
function Instala($t) {
  "--- $t"; $p = Start-Process -FilePath (Resolve-Path "sal\Editor2-Windows.exe") -PassThru; $fin = $false; $vistos = @()
  for ($k = 0; $k -lt 80 -and -not $fin; $k++) {
    Start-Sleep 1; $ids = Get-Process | Where-Object { $_.ProcessName -like "Editor2-Windows*" } | ForEach-Object { $_.Id }; if (-not $ids) { continue }
    $bs = foreach ($id in $ids) { [System.Windows.Automation.AutomationElement]::RootElement.FindAll("Children", (New-Object System.Windows.Automation.PropertyCondition ([System.Windows.Automation.AutomationElement]::ProcessIdProperty), $id)) | ForEach-Object { $_.FindAll("Descendants", (New-Object System.Windows.Automation.PropertyCondition ([System.Windows.Automation.AutomationElement]::ControlTypeProperty), ([System.Windows.Automation.ControlType]::Button))) } }
    foreach ($n in "OK", "Aceptar", "Finalizar", "Instalar") {
      $b = $bs | Where-Object { $_.Current.Name.Replace("&", "") -eq $n -and $_.Current.IsEnabled -and -not $_.Current.IsOffscreen } | Select-Object -First 1; if (-not $b) { continue }
      Start-Sleep 1; Captura "$t-$n"; $vistos += $n; try { $b.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke() } catch { "    (no se deja pulsar «$n»: $_)" }; $fin = $n -eq "Finalizar"; break
    }
  }
  for ($k = 0; $k -lt 20 -and -not (App); $k++) { Start-Sleep 1 }; Start-Sleep 6; Captura "$t-abierta"
  "    ha pedido: $($vistos -join ', ') · instalada: $(Version) · en la lista de programas: $(@(Entradas) -join ', ') · se ha abierto sola: $([bool](App)) · instalador cerrado: $($p.HasExited)"
  if (-not $fin) { $script:mal += "$t no llega al final" }; if ((Version) -ne $quiero) { $script:mal += "$t deja la $(Version)" }; if (@(Entradas).Count -ne 1) { $script:mal += "$t deja $(@(Entradas).Count) entradas" }; if (-not (App)) { $script:mal += "$t no abre la app" }
}
"--- la publicada"; $p = Start-Process -FilePath (Resolve-Path "anterior\Editor2-Windows.exe") -ArgumentList $(if ((Get-Item anterior\Editor2-Windows.exe).VersionInfo.FileDescription -like "*Setup*") { "/SILENT" } else { " " }) -PassThru; for ($k = 0; $k -lt 40 -and -not $p.HasExited; $k++) { Start-Sleep 1 }; Start-Sleep 3; "    instalada: $(Version)"
# con la app abierta y una foto en el editor
$f = (Get-ChildItem fotos\*.png | Select-Object -First 1).FullName; if (-not $f) { $f = "$PWD\foto.jpg" }
Start-Process -FilePath "$dir\Editor 2.exe" -ArgumentList "`"$f`""; Start-Sleep 25; Captura "app-de-antes"
Instala "1-encima-con-la-app-abierta"
$i = "$env:LOCALAPPDATA\Editor 2 datos\estudio\indice.json"; "    fotos guardadas: $(if (Test-Path $i) { (Get-Content $i -Raw | ConvertFrom-Json).fotos.Count } else { 'ninguna' })"
Instala "2-la-misma-con-la-app-abierta"
Get-Process "Editor 2" -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
Instala "3-la-misma-otra-vez"
Get-ChildItem "$env:USERPROFILE\Desktop", "$env:APPDATA\Microsoft\Windows\Start Menu\Programs" -Recurse -Filter "Editor*" -ErrorAction SilentlyContinue | ForEach-Object { "acceso directo: $($_.FullName)" }
Get-Process "Editor 2" -ErrorAction SilentlyContinue | Stop-Process -Force
if ($mal) { $mal | ForEach-Object { "FALLO del instalador: $_" }; exit 1 } else { "INSTALADOR bien" }

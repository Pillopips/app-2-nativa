# Arrastra fotos de verdad, con el ratón, desde una ventana de Windows a la app.
Add-Type -AssemblyName System.Windows.Forms, System.Drawing, UIAutomationClient, UIAutomationTypes
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class R { [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y); [DllImport("user32.dll")] public static extern void mouse_event(uint f, int x, int y, int d, int e); [DllImport("user32.dll")] public static extern bool MoveWindow(IntPtr h, int x, int y, int w, int a, bool r); [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h); }
"@
$script:n = 0; $env:SKIKO_RENDER_API = "SOFTWARE"; $env:EDITOR2_PRUEBA = $null; $env:EDITOR2_CARPETA = "$PWD\datos-arrastre"; $dir = "$env:LOCALAPPDATA\Editor 2"; $idx = "$PWD\datos-arrastre\estudio\indice.json"
function Captura($t) { $b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $i = New-Object System.Drawing.Bitmap $b.Width, $b.Height; [System.Drawing.Graphics]::FromImage($i).CopyFromScreen(0, 0, 0, 0, $i.Size); $script:n++; $i.Save("$PWD\cap\arrastrar-$script:n-$t.jpg", [System.Drawing.Imaging.ImageFormat]::Jpeg) }
function Fotos { if (Test-Path $idx) { (Get-Content $idx -Raw | ConvertFrom-Json).fotos.Count } else { 0 } }
New-Item -ItemType Directory -Force "para-arrastrar\Viaje" | Out-Null; $fs = Get-ChildItem fotos\*.png; if ($fs.Count -lt 4) { 1..4 | ForEach-Object { Copy-Item foto.jpg "para-arrastrar\foto$_.jpg" } } else { $fs | Select-Object -First 3 | Copy-Item -Destination para-arrastrar; $fs | Select-Object -Last 2 | Copy-Item -Destination para-arrastrar\Viaje }
Copy-Item compose\pruebas\iphone.heic para-arrastrar\Viaje; Set-Content para-arrastrar\nota.txt "no es una foto"; $habia = (Get-ChildItem para-arrastrar -Recurse -File).Count
$app = Start-Process -FilePath "$dir\Editor 2.exe" -PassThru; Start-Sleep 12; $h = (Get-Process | Where-Object { $_.MainWindowTitle -eq "Editor 2" } | Select-Object -First 1).MainWindowHandle; [void][R]::MoveWindow($h, 820, 0, 1090, 1000, $true)
Start-Process explorer.exe "$PWD\para-arrastrar"; Start-Sleep 6
$raiz = [System.Windows.Automation.AutomationElement]::RootElement; $q = New-Object System.Windows.Automation.PropertyCondition ([System.Windows.Automation.AutomationElement]::ClassNameProperty), "CabinetWClass"; $e = $raiz.FindFirst("Children", $q); [void][R]::MoveWindow([IntPtr]$e.Current.NativeWindowHandle, 0, 0, 800, 800, $true); Start-Sleep 2; [void][R]::SetForegroundWindow([IntPtr]$e.Current.NativeWindowHandle); Start-Sleep 1
function Sitio($n) { $c = New-Object System.Windows.Automation.PropertyCondition ([System.Windows.Automation.AutomationElement]::ControlTypeProperty), ([System.Windows.Automation.ControlType]::ListItem); $i = $e.FindAll("Descendants", $c) | Where-Object { $_.Current.Name -like "$n*" } | Select-Object -First 1; if (-not $i) { return $null }; $r = $i.Current.BoundingRectangle; , @([int]($r.X + 24), [int]($r.Y + $r.Height / 2)) }
function Arrastra($n, $t) {
  $a = Sitio $n; if (-not $a) { "no se ve «$n» en la carpeta"; return }; [void][R]::SetForegroundWindow([IntPtr]$e.Current.NativeWindowHandle); Start-Sleep 1
  [void][R]::SetCursorPos($a[0], $a[1]); Start-Sleep -Milliseconds 300; [R]::mouse_event(2, 0, 0, 0, 0); Start-Sleep -Milliseconds 300
  for ($k = 1; $k -le 30; $k++) { [void][R]::SetCursorPos($a[0] + (1400 - $a[0]) * $k / 30, $a[1] + (500 - $a[1]) * $k / 30); Start-Sleep -Milliseconds 30 }
  Start-Sleep 1; Captura "$t-encima"; [R]::mouse_event(4, 0, 0, 0, 0); Start-Sleep 7; Captura "$t-soltada"; "    $t ($n): $(Fotos) fotos en el Estudio"
}
Captura "antes"; $primera = (Get-ChildItem para-arrastrar -File | Where-Object Extension -ne ".txt" | Select-Object -First 1).BaseName; $segunda = (Get-ChildItem para-arrastrar -File | Where-Object Extension -ne ".txt" | Select-Object -Index 1).BaseName
Arrastra $primera "una-foto"; $a = Fotos; Arrastra $segunda "con-otra-abierta"; $b = Fotos; Arrastra "Viaje" "una-carpeta"; $c = Fotos; Arrastra "nota" "no-es-foto"; $d = Fotos
Get-Process "Editor 2" -ErrorAction SilentlyContinue | Stop-Process -Force; Get-Process explorer -ErrorAction SilentlyContinue | Out-Null
$quedan = (Get-ChildItem para-arrastrar -Recurse -File).Count
if ($a -eq 1 -and $b -eq 2 -and $c -eq 5 -and $d -eq 5 -and $quedan -eq $habia) { "ARRASTRAR bien (los originales siguen en su carpeta: $quedan de $habia)" } else { "FALLO al arrastrar: $a, $b, $c, $d fotos; quedan $quedan archivos de $habia"; exit 1 }

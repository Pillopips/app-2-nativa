# Abre el programa en el Windows de GitHub (sin tarjeta gráfica), mide, lo maneja con el ratón y el teclado y saca capturas.
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class U { [StructLayout(LayoutKind.Sequential)] public struct P { public int X; public int Y; }
  [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h, ref P p); [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y); [DllImport("user32.dll")] public static extern void mouse_event(uint f, int x, int y, int d, int e); [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h); }
"@
try { Set-DisplayResolution -Width 1920 -Height 1080 -Force } catch { "resolución: $_" }
function Captura($n) { $b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $i = New-Object System.Drawing.Bitmap $b.Width, $b.Height; $g = [System.Drawing.Graphics]::FromImage($i); $g.CopyFromScreen(0, 0, 0, 0, $i.Size); $i.Save("$PWD\cap\$n.jpg", [System.Drawing.Imaging.ImageFormat]::Jpeg) }
$env:SKIKO_RENDER_API = "SOFTWARE"; $env:EDITOR2_PRUEBA = "$PWD\foto.jpg"; $env:EDITOR2_SALIDA = "$PWD\medida.txt"; $env:EDITOR2_CARPETA = "$PWD\datos"
$fotos = Get-ChildItem "$PWD\fotos\*.png" | Select-Object -First 12 | ForEach-Object { "`"$($_.FullName)`"" }; if (-not $fotos) { $fotos = @("`"$PWD\foto.jpg`"") }
$p = Start-Process -FilePath "$PWD\programa\Editor 2.exe" -ArgumentList ($fotos -join ' ') -PassThru -RedirectStandardError err.txt -RedirectStandardOutput sal.txt
for ($k = 0; $k -lt 120 -and -not (Test-Path medida.txt) -and -not $p.HasExited; $k++) { Start-Sleep 5 }
Start-Sleep 25; $w = Get-Process | Where-Object { $_.MainWindowTitle -eq "Editor 2" } | Select-Object -First 1; $h = $w.MainWindowHandle; [void][U]::SetForegroundWindow($h)
$o = New-Object U+P; [void][U]::ClientToScreen($h, [ref]$o); "ventana en $($o.X), $($o.Y)"
function Va($x, $y) { [void][U]::SetCursorPos($o.X + $x, $o.Y + $y); Start-Sleep -Milliseconds 120 }
function Clic($x, $y) { Va $x $y; [U]::mouse_event(2, 0, 0, 0, 0); Start-Sleep -Milliseconds 40; [U]::mouse_event(4, 0, 0, 0, 0); Start-Sleep -Milliseconds 60 }
function Rueda([int]$n) { [U]::mouse_event(0x800, 0, 0, $n * 120, 0); Start-Sleep -Milliseconds 80 }
function Teclas($t) { [System.Windows.Forms.SendKeys]::SendWait($t); Start-Sleep -Milliseconds 300 }
Captura "windows-1-estudio"
Teclas "^+n"; Teclas "Viajes{ENTER}"; Start-Sleep 1; Captura "windows-2-carpeta-nueva"; Clic 100 28; Clic 90 72; Start-Sleep 1
Clic 120 366; Start-Sleep 6; Captura "windows-3-elegir-carpeta"; Teclas "{ESC}"; Start-Sleep 1
Clic 350 190; Clic 350 190; Start-Sleep 30; Captura "windows-4-editor"
Clic 1280 82; Teclas "portra"; Start-Sleep 12; Captura "windows-5-buscar"; Teclas "{ESC}"
Va 250 400; 1..5 | ForEach-Object { Rueda -1 }; Start-Sleep 1; Captura "windows-6-rueda-en-el-panel"; 1..8 | ForEach-Object { Rueda 1 }
Va 760 450; 1..4 | ForEach-Object { Rueda 1 }; Start-Sleep 2; Captura "windows-7-ampliada"; Teclas "^0"; Va 720 26; Start-Sleep 2; Captura "windows-8-pista"
"cerrado: $($p.HasExited)"; Get-Content err.txt, sal.txt -ErrorAction SilentlyContinue | Select-Object -Last 40
Get-Process | Where-Object { $_.MainWindowTitle -eq "Editor 2" } | Stop-Process -Force

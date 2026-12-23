# Abre el programa en el Windows de GitHub (sin tarjeta gráfica), mide y saca una captura.
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
function Captura($n) { $b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $i = New-Object System.Drawing.Bitmap $b.Width, $b.Height; $g = [System.Drawing.Graphics]::FromImage($i); $g.CopyFromScreen(0, 0, 0, 0, $i.Size); $i.Save("$PWD\cap\$n.jpg", [System.Drawing.Imaging.ImageFormat]::Jpeg) }
$env:SKIKO_RENDER_API = "SOFTWARE"; $env:EDITOR2_PRUEBA = "$PWD\foto.jpg"; $env:EDITOR2_SALIDA = "$PWD\medida.txt"; $env:EDITOR2_CARPETA = "$PWD\datos"
$p = Start-Process -FilePath "$PWD\programa\Editor 2.exe" -ArgumentList "`"$PWD\foto.jpg`"" -PassThru -RedirectStandardError err.txt -RedirectStandardOutput sal.txt
for ($k = 0; $k -lt 120 -and -not (Test-Path medida.txt) -and -not $p.HasExited; $k++) { Start-Sleep 5 }
Start-Sleep 60; Captura "windows"; "cerrado: $($p.HasExited)"; Get-Content err.txt, sal.txt -ErrorAction SilentlyContinue | Select-Object -Last 40
if (-not $p.HasExited) { $p.Kill() }

# Abre los instaladores como con un doble clic y mira qué versión queda puesta. Lo que se ve en pantalla, en cap/.
Add-Type -AssemblyName System.Windows.Forms, System.Drawing; New-Item -ItemType Directory -Force cap | Out-Null
$dir = "$env:LOCALAPPDATA\Editor 2"; $script:n = 0
function Captura($t) { $b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $i = New-Object System.Drawing.Bitmap $b.Width, $b.Height; [System.Drawing.Graphics]::FromImage($i).CopyFromScreen(0, 0, 0, 0, $i.Size); $script:n++; $i.Save("$PWD\cap\$('{0:d2}' -f $script:n)-$t.jpg", [System.Drawing.Imaging.ImageFormat]::Jpeg) }
function Version { $c = "$dir\app\Editor 2.cfg"; if (Test-Path $c) { (Select-String -Path $c -Pattern 'app-version=(.*)').Matches[0].Groups[1].Value + " (hecha " + (Get-Item "$dir\Editor 2.exe").LastWriteTimeUtc.ToString("HH:mm") + ")" } else { "nada" } }
function Instala($exe, $t) {
  "--- $t ($exe)"; $a = Get-Date; $p = Start-Process -FilePath (Resolve-Path $exe) -PassThru
  for ($k = 0; $k -lt 60 -and -not $p.HasExited; $k++) { Start-Sleep 1; if ($k -in 1, 4, 10, 20, 40) { Captura "$t-$k"; Get-Process | Where-Object { $_.MainWindowTitle } | ForEach-Object { "    ventana: $($_.ProcessName) «$($_.MainWindowTitle)»" } } }
  if ($p.HasExited) { "    se ha cerrado solo a los $([int]((Get-Date) - $a).TotalSeconds) s, código $($p.ExitCode)" } else { "    SIGUE ABIERTO al cabo de un minuto"; Captura "$t-abierto"; Get-Process msiexec -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue; $p | Stop-Process -Force -ErrorAction SilentlyContinue }
  Start-Sleep 2; "    instalada: $(Version)"
  Get-WinEvent -FilterHashtable @{ LogName = 'Application'; ProviderName = 'MsiInstaller'; StartTime = $a } -ErrorAction SilentlyContinue | Sort-Object TimeCreated | ForEach-Object { "    windows: [$($_.Id)] $($_.Message.Split("`n")[0])" }
}
Instala "vieja\Editor2-Windows.exe" "1-primera-vez"
Instala "vieja\Editor2-Windows.exe" "2-la-misma-otra-vez"
Instala "igual\Editor2-Windows.exe" "3-misma-version-otra-compilacion"
$e = Start-Process -FilePath "$dir\Editor 2.exe" -PassThru; Start-Sleep 25; Captura "app-abierta"
Instala "nueva\Editor2-Windows.exe" "4-nueva-con-la-app-abierta"
Get-Process | Where-Object { $_.ProcessName -like "Editor 2*" } | Stop-Process -Force; Start-Sleep 2
Instala "nueva\Editor2-Windows.exe" "5-nueva-con-la-app-cerrada"
Get-ChildItem "$env:USERPROFILE\Desktop", "$env:APPDATA\Microsoft\Windows\Start Menu\Programs" -Recurse -Filter "Editor*" -ErrorAction SilentlyContinue | ForEach-Object { "acceso directo: $($_.FullName)" }
$e = Start-Process -FilePath "$dir\Editor 2.exe" -PassThru; Start-Sleep 25; Captura "final"; "abre: $(-not $e.HasExited)"

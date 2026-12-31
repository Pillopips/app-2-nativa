# De una sola vez: ¿sale el aviso de seguridad con la marca de «viene de internet» y sin ella?
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
function Captura($t) { $b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $i = New-Object System.Drawing.Bitmap $b.Width, $b.Height; [System.Drawing.Graphics]::FromImage($i).CopyFromScreen(0, 0, 0, 0, $i.Size); $i.Save("$PWD\cap\aviso-$t.jpg", [System.Drawing.Imaging.ImageFormat]::Jpeg) }
(Get-CimInstance Win32_OperatingSystem).Caption; $e = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer"; $p = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System"
"SmartScreen antes: $((Get-ItemProperty $e).SmartScreenEnabled) / política $((Get-ItemProperty $p -ErrorAction SilentlyContinue).EnableSmartScreen)"
Set-ItemProperty $e SmartScreenEnabled "Warn"; New-Item $p -Force | Out-Null; Set-ItemProperty $p EnableSmartScreen 1 -Type DWord; Set-ItemProperty $p ShellSmartScreenLevel "Warn"
Get-Process "Editor 2" -ErrorAction SilentlyContinue | Stop-Process -Force
if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { Start-Process explorer.exe; Start-Sleep 5 }
New-Item -ItemType Directory -Force aviso | Out-Null; $h = (New-Object -ComObject Shell.Application)
foreach ($c in "sin-marca", "con-marca") {
  $f = "$PWD\aviso\$c.exe"; Copy-Item siguiente\Editor2-Windows.exe $f
  if ($c -eq "con-marca") { Set-Content $f -Stream Zone.Identifier -Value "[ZoneTransfer]`r`nZoneId=3`r`nHostUrl=https://github.com/Pillopips/app-2-nativa/releases/download/android-pc-latest/Editor2-Windows.exe" }
  "--- $c · flujos: $((Get-Item $f -Stream *).Stream -join ' ')"
  # como un doble clic
  Start-Process explorer.exe "`"$f`""; Start-Sleep 15; Captura $c
  "    instalador abierto: $([bool](Get-Process "$c*" -ErrorAction SilentlyContinue)) · smartscreen: $([bool](Get-Process smartscreen -ErrorAction SilentlyContinue)) · ventanas: $((Get-Process | Where-Object MainWindowTitle | ForEach-Object { "$($_.ProcessName)=«$($_.MainWindowTitle)»" }) -join ' | ')"
  if ($c -eq "con-marca") { Add-Type 'using System; using System.Runtime.InteropServices; public static class M { [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y); [DllImport("user32.dll")] public static extern void mouse_event(uint f, int x, int y, int d, int e); }'
    $b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; [void][M]::SetCursorPos([int]($b.Width * 0.6), [int]($b.Height * 0.655)); Start-Sleep 1; [M]::mouse_event(2, 0, 0, 0, 0); Start-Sleep -Milliseconds 80; [M]::mouse_event(4, 0, 0, 0, 0); Start-Sleep 2; Captura "cerrado" }
  Get-Process "$c*", smartscreen -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
}

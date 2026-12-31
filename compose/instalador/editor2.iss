; Instalador de Editor 2 para Windows (Inno Setup, gratuito). Sustituye al que hacía jpackage hasta la 0.5: aquel se cerraba sin decir nada si la
; versión ya estaba puesta, preguntaba en inglés si la app estaba abierta y no avisaba al terminar.
;
; La versión nueva se prepara entera en {app}\nueva y al final se cambia por la que había, que se aparta en {app}\anterior: si algo falla antes o durante
; el cambio, se queda la de antes. Con /ACTUALIZA=si (lo llama la propia app, ver Actualiza.kt) no pregunta nada, no cierra la app hasta el momento del
; cambio y la vuelve a abrir siempre, haya salido bien o mal. Si no ha podido, sale con el código 9.
;   iscc /DVersion=0.5.1 /DPrograma=C:\ruta\programa editor2.iss        (programa = la carpeta que deja «gradle createDistributable»)
#ifndef Version
  #define Version "0.0.0"
#endif
#ifndef Programa
  #define Programa "..\..\programa"
#endif

[Setup]
AppId={{8C1E5A0B-2C0D-4E57-9C3F-6B1C7F0E2A52}
AppName=Editor 2
AppVersion={#Version}
AppVerName=Editor 2 {#Version}
AppPublisher=Pillopips
VersionInfoVersion={#Version}
DefaultDirName={localappdata}\Editor 2
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
DisableWelcomePage=yes
DisableDirPage=yes
DisableProgramGroupPage=yes
DisableReadyPage=yes
CloseApplications=no
SetupIconFile=..\app\icono.ico
UninstallDisplayIcon={app}\Editor 2.exe
UninstallDisplayName=Editor 2
WizardStyle=modern
Compression=lzma2/fast
SolidCompression=yes
OutputDir=..\..\sal
OutputBaseFilename=Editor2-Windows

[Languages]
Name: "es"; MessagesFile: "compiler:Languages\Spanish.isl"

[Messages]
es.FinishedHeadingLabel=Editor 2 {#Version} ya está instalado
es.FinishedLabel=Tus fotos y ediciones siguen como estaban.%n%nTienes un acceso directo en el escritorio y otro en el menú Inicio.
es.FinishedLabelNoIcons=Tus fotos y ediciones siguen como estaban.
es.ClickFinish=

; restos de una instalación que se cortara (las fotos y ediciones están en otra carpeta: «Editor 2 datos»)
[InstallDelete]
Type: filesandordirs; Name: "{app}\nueva"
Type: files; Name: "{app}\is-*.tmp"

[Files]
Source: "{#Programa}\*"; DestDir: "{app}\nueva"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\Editor 2"; Filename: "{app}\Editor 2.exe"
Name: "{autodesktop}\Editor 2"; Filename: "{app}\Editor 2.exe"

[Run]
Filename: "{app}\Editor 2.exe"; Description: "Abrir Editor 2"; Flags: nowait postinstall; Check: not EsActualizacion

[UninstallDelete]
Type: filesandordirs; Name: "{app}\app"
Type: filesandordirs; Name: "{app}\runtime"
Type: filesandordirs; Name: "{app}\nueva"
Type: filesandordirs; Name: "{app}\anterior"
Type: files; Name: "{app}\Editor 2.*"
Type: dirifempty; Name: "{app}"

[Code]
const CLAVE = 'Software\Microsoft\Windows\CurrentVersion\Uninstall\{8C1E5A0B-2C0D-4E57-9C3F-6B1C7F0E2A52}_is1';
var Fallo: Boolean; VersionDeAntes: String;

function FindWindowW(Clase, Titulo: String): HWND; external 'FindWindowW@user32.dll stdcall';
function MsiEnumRelatedProductsW(Familia: String; Reservado, Cual: DWORD; Codigo: String): UINT; external 'MsiEnumRelatedProductsW@msi.dll stdcall delayload';

{ La ventana de la app (las de Java son de esta clase; así no se confunde con una carpeta que se llame igual) }
function Ventana: HWND;
begin
  Result := FindWindowW('SunAwtFrame', 'Editor 2');
end;

function EsActualizacion: Boolean;
begin
  Result := ExpandConstant('{param:ACTUALIZA|no}') <> 'no';
end;

{ La cierra como con la X: la foto a medias se queda guardada como borrador. Puede haber más de una abierta: se le pide a cada una }
function Cierra: Boolean;
var K: Integer; V: HWND;
begin
  V := 0;
  for K := 1 to 200 do begin
    if Ventana = 0 then Break;
    if Ventana <> V then begin
      V := Ventana;
      PostMessage(V, 16, 0, 0);
    end;
    Sleep(200);
  end;
  Result := Ventana = 0;
end;

function PrepareToInstall(var Reiniciar: Boolean): String;
var K: Integer; Codigo: String; R: Integer;
begin
  Result := '';
  if EsActualizacion then Exit;
  if Ventana <> 0 then begin
    if SuppressibleMsgBox('Editor 2 está abierto. Se va a cerrar para actualizarlo; si tienes una foto a medias, se guarda como borrador.', mbInformation, MB_OKCANCEL, IDOK) <> IDOK then begin
      Result := 'Cierra Editor 2 y vuelve a abrir este instalador.';
      Exit;
    end;
    if not Cierra then begin
      Result := 'Editor 2 sigue abierto. Ciérralo y vuelve a abrir este instalador.';
      Exit;
    end;
    Sleep(1500);
  end;
  { Hasta la 0.5 se instalaba con el sistema de Windows (MSI): se quita esa versión, sin tocar las fotos }
  for K := 0 to 9 do begin
    Codigo := StringOfChar(' ', 39);
    if MsiEnumRelatedProductsW('{5B0F6C0E-9A53-4A3E-8F0C-2D6E2C7F1E42}', 0, 0, Codigo) <> 0 then Break;
    if not Exec(ExpandConstant('{sys}\msiexec.exe'), '/x ' + Copy(Codigo, 1, 38) + ' /qn /norestart', '', SW_HIDE, ewWaitUntilTerminated, R) then Break;
    Log('Versión anterior quitada: ' + Copy(Codigo, 1, 38) + ', código ' + IntToStr(R));
    if R <> 0 then Break;
  end;
end;

function Existe(N: String): Boolean;
begin
  Result := FileExists(N) or DirExists(N);
end;

{ Cambiar de sitio un archivo o carpeta. Se insiste medio minuto: la app puede estar acabando de cerrarse, o el antivirus mirando los archivos nuevos }
function Mueve(De, A: String): Boolean;
var K: Integer;
begin
  for K := 1 to 120 do begin
    Result := RenameFile(De, A);
    if Result then Exit;
    Sleep(250);
  end;
  Log('No se deja mover: ' + De);
end;

{ Pone lo de «nueva» en su sitio y aparta lo que había. Si algo no se deja, lo deja todo como estaba }
function Cambia: Boolean;
var B: String; F: TFindRec; L: TStringList; I, Hasta: Integer;
begin
  B := ExpandConstant('{app}\');
  L := TStringList.Create;
  if FindFirst(B + 'nueva\*', F) then begin
    repeat
      if (F.Name <> '.') and (F.Name <> '..') then L.Add(F.Name);
    until not FindNext(F);
    FindClose(F);
  end;
  { de una vez que se cortara la luz justo en el cambio }
  DelTree(B + 'anterior', True, True, True);
  Result := (L.Count > 0) and ForceDirectories(B + 'anterior');
  Hasta := -1;
  for I := 0 to L.Count - 1 do begin
    if not Result then Break;
    Hasta := I;
    if Existe(B + L[I]) then Result := Mueve(B + L[I], B + 'anterior\' + L[I]);
    if Result then Result := Mueve(B + 'nueva\' + L[I], B + L[I]);
  end;
  if Result then
    DelTree(B + 'anterior', True, True, True)
  else begin
    for I := Hasta downto 0 do
      if Existe(B + 'anterior\' + L[I]) then begin
        if Existe(B + L[I]) then Mueve(B + L[I], B + 'nueva\' + L[I]);
        Mueve(B + 'anterior\' + L[I], B + L[I]);
      end;
    { solo si ha quedado vacía }
    RemoveDir(B + 'anterior');
  end;
  DelTree(B + 'nueva', True, True, True);
  L.Free;
end;

procedure CurStepChanged(Paso: TSetupStep);
begin
  if Paso = ssInstall then RegQueryStringValue(HKCU, CLAVE, 'DisplayVersion', VersionDeAntes);
  if Paso = ssPostInstall then begin
    Fallo := EsActualizacion and not Cierra;
    if Fallo then DelTree(ExpandConstant('{app}\nueva'), True, True, True) else Fallo := not Cambia;
    if Fallo then begin
      Log('No se ha podido cambiar de versión: se queda la de antes');
      if VersionDeAntes <> '' then RegWriteStringValue(HKCU, CLAVE, 'DisplayVersion', VersionDeAntes);
    end;
  end;
end;

procedure CurPageChanged(Pagina: Integer);
begin
  if (Pagina = wpFinished) and Fallo then begin
    WizardForm.FinishedHeadingLabel.Caption := 'No se ha podido instalar Editor 2 {#Version}';
    WizardForm.FinishedLabel.Caption := 'Algún programa tiene cogidos los archivos de Editor 2. Se ha quedado la versión que había, con tus fotos y ediciones.' + #13#10#13#10 + 'Reinicia el PC y vuelve a abrir este instalador.';
  end;
end;

function GetCustomSetupExitCode: Integer;
begin
  if Fallo then Result := 9 else Result := 0;
end;

{ Al actualizarse desde dentro, la app se vuelve a abrir pase lo que pase (si no ha llegado a cerrarse, no hace falta) }
procedure DeinitializeSetup;
var R: Integer; D: String;
begin
  D := ExpandConstant('{localappdata}\Editor 2');
  if EsActualizacion and (Ventana = 0) then Exec(D + '\Editor 2.exe', '', D, SW_SHOWNORMAL, ewNoWait, R);
end;

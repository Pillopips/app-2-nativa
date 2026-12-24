; Instalador de Editor 2 para Windows (Inno Setup, gratuito). Sustituye al que hacía jpackage hasta la 0.5: aquel se cerraba sin decir nada si la
; versión ya estaba puesta, preguntaba en inglés si la app estaba abierta y no avisaba al terminar.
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

; lo de una versión anterior que ya no hace falta (las fotos y ediciones están en otra carpeta: «Editor 2 datos»)
[InstallDelete]
Type: filesandordirs; Name: "{app}\app"
Type: filesandordirs; Name: "{app}\runtime"

[Files]
Source: "{#Programa}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\Editor 2"; Filename: "{app}\Editor 2.exe"
Name: "{autodesktop}\Editor 2"; Filename: "{app}\Editor 2.exe"

[Run]
Filename: "{app}\Editor 2.exe"; Description: "Abrir Editor 2"; Flags: nowait postinstall

[UninstallDelete]
Type: dirifempty; Name: "{app}"

[Code]
function FindWindowW(Clase, Titulo: String): HWND; external 'FindWindowW@user32.dll stdcall';
function MsiEnumRelatedProductsW(Familia: String; Reservado, Cual: DWORD; Codigo: String): UINT; external 'MsiEnumRelatedProductsW@msi.dll stdcall delayload';

{ La ventana de la app (las de Java son de esta clase; así no se confunde con una carpeta que se llame igual) }
function Ventana: HWND;
begin
  Result := FindWindowW('SunAwtFrame', 'Editor 2');
end;

{ Si está abierta, se cierra como con la X: la foto a medias se queda guardada como borrador }
function PrepareToInstall(var Reiniciar: Boolean): String;
var K: Integer; Codigo: String; R: Integer; V: HWND;
begin
  Result := '';
  if Ventana <> 0 then begin
    if SuppressibleMsgBox('Editor 2 está abierto. Se va a cerrar para actualizarlo; si tienes una foto a medias, se guarda como borrador.', mbInformation, MB_OKCANCEL, IDOK) <> IDOK then begin
      Result := 'Cierra Editor 2 y vuelve a abrir este instalador.';
      Exit;
    end;
    { puede haber más de una abierta: se le pide a cada una que se cierre }
    V := 0;
    for K := 1 to 200 do begin
      if Ventana = 0 then Break;
      if Ventana <> V then begin
        V := Ventana;
        PostMessage(V, 16, 0, 0);
      end;
      Sleep(200);
    end;
    if Ventana <> 0 then begin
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

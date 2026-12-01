[Setup]
AppId=ChromaControlFixedPersonal
AppName=Chroma Control Fixed (Personal)
AppVersion=1.0.0-dev1-fixed
DefaultDirName=C:\Program Files\Chroma Control
DisableDirPage=yes
UsePreviousAppDir=no
PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=output
OutputBaseFilename=ChromaControl-Fixed-Setup
Compression=lzma2
SolidCompression=yes
Uninstallable=yes
[Files]
Source: "ValidateUser.ps1"; Flags: dontcopy
Source: "app\*"; DestDir: "{app}"; Excludes: "Qt5Core.dll,Qt5Gui.dll,Qt5Widgets.dll"; Flags: recursesubdirs createallsubdirs ignoreversion
Source: "OpenRGB.json"; DestDir: "{localappdata}\ChromaControl\config"; Flags: onlyifdoesntexist uninsneveruninstall
Source: "ChromaControl.db"; DestDir: "{localappdata}\ChromaControl"; Flags: onlyifdoesntexist uninsneveruninstall
Source: "Configure.ps1"; DestDir: "{app}"
Source: "Remove.ps1"; DestDir: "{app}"
Source: "OpenRGB_1.1_Windows_64_8e16de2.msi"; Flags: dontcopy
Source: "PawnIO_setup.exe"; Flags: dontcopy
[Icons]
Name: "{group}\Chroma Control"; Filename: "{app}\ChromaControl.App.exe"
[UninstallRun]
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy RemoteSigned -File ""{app}\Remove.ps1"""; Flags: waituntilterminated; RunOnceId: "RemoveTask"
[Code]
function InitializeSetup(): Boolean;
var
  Code: Integer;
begin
  Result := False;

  ExtractTemporaryFile('ValidateUser.ps1');

  if not Exec(
    ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'),
    '-NoProfile -ExecutionPolicy RemoteSigned -File "' +
    ExpandConstant('{tmp}\ValidateUser.ps1') + '"',
    '', SW_HIDE, ewWaitUntilTerminated, Code
  ) then begin
    MsgBox('User validation could not be started.', mbError, MB_OK);
    exit;
  end;

  if Code <> 0 then begin
    MsgBox('Please run Setup from your own administrator account.',
      mbError, MB_OK);
    exit;
  end;

  if DirExists('C:\Program Files\Chroma Control') or
     DirExists(ExpandConstant('{localappdata}\ChromaControl')) then begin
    MsgBox('Existing Chroma Control installation or settings found. No changes were made.',
      mbError, MB_OK);
    exit;
  end;

  Result := True;
end;
function PrepareToInstall(var NeedsRestart: Boolean): String;
var Code: Integer;
begin
  Result := '';
  if not FileExists('C:\Program Files\OpenRGB\OpenRGB.exe') then begin
    ExtractTemporaryFile('OpenRGB_1.1_Windows_64_8e16de2.msi');
    if not Exec(ExpandConstant('{sys}\msiexec.exe'), '/i "' + ExpandConstant('{tmp}\OpenRGB_1.1_Windows_64_8e16de2.msi') + '" /norestart', '', SW_SHOW, ewWaitUntilTerminated, Code) then begin Result := 'Could not launch OpenRGB installer.'; exit; end;
    if Code <> 0 then begin Result := 'OpenRGB installer did not complete successfully. Exit code: ' + IntToStr(Code); exit; end;
  end;
  if not FileExists('C:\Program Files\OpenRGB\OpenRGB.exe') then begin Result := 'Expected OpenRGB path not found.'; exit; end;
  ExtractTemporaryFile('PawnIO_setup.exe');
  if not Exec(ExpandConstant('{tmp}\PawnIO_setup.exe'), '', '', SW_SHOW, ewWaitUntilTerminated, Code) then begin Result := 'Could not launch PawnIO installer.'; exit; end;
  if Code <> 0 then begin Result := 'PawnIO installer returned code: ' + IntToStr(Code); exit; end;
end;
procedure CurStepChanged(CurStep: TSetupStep);
var Code: Integer;
begin
  if CurStep = ssPostInstall then begin
    if not Exec(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'), '-NoProfile -ExecutionPolicy RemoteSigned -File "' + ExpandConstant('{app}\Configure.ps1') + '"', '', SW_SHOW, ewWaitUntilTerminated, Code) then MsgBox('Could not launch task configuration.', mbError, MB_OK)
    else if Code <> 0 then MsgBox('Task configuration failed. Check PowerShell policy and prerequisite installation. Exit code: ' + IntToStr(Code), mbError, MB_OK);
  end;
end;

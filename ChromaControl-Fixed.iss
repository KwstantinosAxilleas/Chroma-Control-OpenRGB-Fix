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
OutputBaseFilename=ChromaControl-Fixed-Setup-CleanUninstall
Compression=lzma2
SolidCompression=yes
Uninstallable=yes
[Files]
Source: "ValidateUser.ps1"; Flags: dontcopy
Source: "app\*"; DestDir: "{app}"; Excludes: "Qt5Core.dll,Qt5Gui.dll,Qt5Widgets.dll"; Flags: recursesubdirs createallsubdirs ignoreversion
Source: "OpenRGB.json"; DestDir: "{localappdata}\ChromaControl\config"; Flags: onlyifdoesntexist
Source: "ChromaControl.db"; DestDir: "{localappdata}\ChromaControl"; Flags: onlyifdoesntexist
Source: "Configure.ps1"; DestDir: "{app}"
Source: "Remove.ps1"; DestDir: "{app}"
Source: "OpenRGB_1.1_Windows_64_8e16de2.msi"; Flags: dontcopy
Source: "PawnIO_setup.exe"; Flags: dontcopy
[Icons]
Name: "{group}\Chroma Control"; Filename: "{app}\ChromaControl.App.exe"
[UninstallDelete]
Type: files; Name: "{app}\ChromaControl.OpenRGB.exe.bak"
Type: dirifempty; Name: "{app}"
Type: filesandordirs; Name: "{localappdata}\ChromaControl"
[UninstallRun]
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy RemoteSigned -File ""{app}\Remove.ps1"""; Flags: waituntilterminated; RunOnceId: "RemoveTask"
[Code]
var
  TaskConfigurationFailed: Boolean;

function GetCustomSetupExitCode(): Integer;
begin
  Result := 0;
  if TaskConfigurationFailed then
    Result := 20;
end;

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
    if (Code = 3010) or (Code = 1641) then begin
      NeedsRestart := True;
      Result := 'Restart Windows, then run Setup again to finish installing Chroma Control.';
      exit;
    end;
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
    if not Exec(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'), '-NoProfile -ExecutionPolicy RemoteSigned -File "' + ExpandConstant('{app}\Configure.ps1') + '"', '', SW_SHOW, ewWaitUntilTerminated, Code) then begin
      TaskConfigurationFailed := True;
      Log('Could not launch task configuration. Windows error: ' + IntToStr(Code));
    end else if Code <> 0 then begin
      TaskConfigurationFailed := True;
      Log('Task configuration failed. PowerShell exit code: ' + IntToStr(Code));
    end;
    if TaskConfigurationFailed then
      SuppressibleMsgBox('Chroma Control files were installed, but automatic startup could not be configured. Check the setup log.', mbError, MB_OK, IDOK);
  end;
end;

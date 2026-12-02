@echo off
setlocal
cd /d "%~dp0" || exit /b 1
set "CHROMA_BUILD_VARIANT=ChromaControl-Fixed-Setup-CleanUninstall"
set "ISCC=%ProgramFiles%\Inno Setup 7\ISCC.exe"
if not exist "%ISCC%" set "ISCC=%ProgramFiles(x86)%\Inno Setup 7\ISCC.exe"
if not exist "%ISCC%" set "ISCC=%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe"
if not exist "%ISCC%" set "ISCC=%ProgramFiles%\Inno Setup 6\ISCC.exe"
if not exist "%ISCC%" (
  echo Inno Setup compiler not found. Install Inno Setup 7.
  exit /b 1
)
"%ISCC%" "%~dp0ChromaControl-Fixed.iss"
if errorlevel 1 exit /b %errorlevel%
powershell.exe -NoProfile -NonInteractive -Command "$ErrorActionPreference = 'Stop'; $name = $env:CHROMA_BUILD_VARIANT + '.exe'; $path = Join-Path $PWD.Path ('output\' + $name); $stream = [IO.File]::OpenRead($path); $sha = [Security.Cryptography.SHA256]::Create(); try { $hash = [BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-','').ToLowerInvariant() } finally { $stream.Dispose(); $sha.Dispose() }; Set-Content -LiteralPath 'output\SHA256SUMS.txt' -Value ($hash + '  ' + $name) -Encoding ascii"
if errorlevel 1 exit /b %errorlevel%
echo Output: output\%CHROMA_BUILD_VARIANT%.exe
exit /b 0

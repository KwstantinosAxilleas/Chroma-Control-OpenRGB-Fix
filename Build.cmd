@echo off
setlocal
cd /d "%~dp0"
set "ISCC=%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe"
if not exist "%ISCC%" set "ISCC=%ProgramFiles%\Inno Setup 6\ISCC.exe"
if not exist "%ISCC%" (
 echo Install Inno Setup 6 from https://jrsoftware.org/isinfo.php first.
 pause
 exit /b 1
)
"%ISCC%" "%~dp0ChromaControl-Fixed.iss"
if errorlevel 1 (echo BUILD FAILED) else (echo Output: output\ChromaControl-Fixed-Setup.exe)
pause

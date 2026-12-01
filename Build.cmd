@echo off
setlocal
cd /d "%~dp0"

set "ISCC="

REM Detect Inno Setup 7 or 6
for %%V in (7 6) do (
    if not defined ISCC (
        if exist "%ProgramFiles%\Inno Setup %%V\ISCC.exe" (
            set "ISCC=%ProgramFiles%\Inno Setup %%V\ISCC.exe"
        )
    )
    if not defined ISCC (
        if exist "%ProgramFiles(x86)%\Inno Setup %%V\ISCC.exe" (
            set "ISCC=%ProgramFiles(x86)%\Inno Setup %%V\ISCC.exe"
        )
    )
)

if not defined ISCC (
    echo Inno Setup 6 or 7 was not found.
    echo Download: https://jrsoftware.org/isinfo.php
    pause
    exit /b 1
)

echo Using compiler: %ISCC%

"%ISCC%" "%~dp0ChromaControl-Fixed.iss"

if errorlevel 1 (
    echo Build failed.
    pause
    exit /b 1
)

echo.
echo Build completed successfully.
echo Output directory: %~dp0output
pause
exit /b 0

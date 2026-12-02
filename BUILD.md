# Build Instructions

This guide explains how to compile the custom
Chroma Control OpenRGB Fix installer.

## Prerequisites

- Windows 10/11 x64
- Inno Setup 6 or 7
- PowerShell 5.1 or later
- Complete build dependencies

Download Inno Setup from:
https://jrsoftware.org/isinfo.php

## Build Dependencies

The following components are required:

- Chroma Control 1.0.0-dev1 application files
- Patched ChromaControl.SDK.OpenRGB.dll
- OpenRGB 1.1 Windows x64 installer (8e16de2)
- PawnIO 2.2.0.0 installer
- Prepared OpenRGB configuration
- Prepared Chroma Control database

Third-party binaries and local databases are intentionally
excluded from the Git repository.

## Expected Directory Structure

    Chroma-Control-OpenRGB-Fix/
    ├── app/
    ├── Build.cmd
    ├── ChromaControl-Fixed.iss
    ├── Configure.ps1
    ├── Remove.ps1
    ├── ValidateUser.ps1
    ├── OpenRGB.json
    ├── ChromaControl.db
    ├── OpenRGB_1.1_Windows_64_8e16de2.msi
    └── PawnIO_setup.exe

The app directory must contain the prepared application
files, including the patched DLL, without the legacy
OpenRGB backend or WinRing0 components.

## Automated Build

1. Obtain the required build dependencies.
2. Place the files in the expected directory structure.
3. Run Build.cmd.
4. The script will locate the Inno Setup compiler.
5. The installer will be compiled into the output directory.

## Manual Build

1. Open Inno Setup Compiler.
2. Open ChromaControl-Fixed.iss.
3. Press Ctrl + F9 to compile.
4. Check the output directory.

## Build Output

    output/ChromaControl-Fixed-Setup-CleanUninstall.exe
    output/SHA256SUMS.txt

`Build.cmd` generates the SHA-256 checksum after a successful compile.

## Security Notes

- Do not disable Windows Defender.
- Do not disable UAC.
- Do not include WinRing0 components.
- Verify third-party installers before packaging.
- Do not distribute personal configuration databases.
- Review all applicable third-party licenses.

## Testing

The installer should be tested in a separate Windows
environment before being used on an existing installation.

Successful compilation does not guarantee successful
installation or hardware compatibility.

## Current Status

Compilation: Successful with Inno Setup 7.1.1.

Clean installation: Pending validation.

Uninstallation: Pending validation.

Reproducible build from repository alone: Pending.

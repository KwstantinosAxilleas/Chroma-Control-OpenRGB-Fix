# Chroma Control – OpenRGB Fix

An unofficial experimental patch for Chroma Control 1.0.0-dev1, integrating OpenRGB 1.1 and PawnIO to improve hardware compatibility and Razer Chroma synchronization.

## Features

- OpenRGB 1.1 backend integration
- PawnIO 2.2.0.0 support
- No dependency on WinRing0
- Improved GPU and DDR5 RAM detection
- Automatic elevated background startup
- HID LampArray detector disabled to prevent duplicate Razer devices
- Windows Defender and UAC remain enabled
- All-in-one Windows installer

## Tested Hardware

| Component | Status |
|---|---|
| ASUS ROG STRIX B650E-F GAMING WIFI | Working |
| ASUS ROG STRIX RTX 5070 Ti | Working |
| G.Skill DDR5 RGB RAM | Working |
| Lian Li ARGB Fans | Working |
| Razer BlackWidow V3 | Working through Synapse |

## Requirements

- Windows 10/11 x64 (tested on Windows 11)
- Razer Synapse with Chroma Studio
- Administrator privileges

OpenRGB and PawnIO are bundled with the custom installer.

## Installation

The installer is currently experimental and pending clean-installation testing.

1. Back up your existing Chroma Control configuration.
2. Remove the previous Chroma Control installation.
3. Restart your computer.
4. Download the installer from the Releases section, once available.
5. Run the installer as Administrator.
6. Follow the installation wizard.
7. Restart your computer.
8. Open Razer Chroma Studio.

## Uninstallation

Uninstall removes Chroma Control and its scheduled task, including settings, logs, and the database in `%LOCALAPPDATA%\ChromaControl`. Back up your settings first. Shared OpenRGB and PawnIO stay installed.

## Technical Changes

The `FindExecutablePath()` method inside
`ChromaControl.SDK.OpenRGB.dll` was modified to use:

    C:\Program Files\OpenRGB\OpenRGB.exe

The existing SDK communication protocol and localhost port 22742 were retained.

Windows Task Scheduler launches `ChromaControl.Service.exe` with elevated privileges 30 seconds after sign-in.

The HID LampArray detector is disabled to prevent OpenRGB from detecting Razer devices already managed by Synapse.

## Security

- No Windows Defender exclusions required.
- No UAC modifications required.
- PawnIO replaces the vulnerable WinRing0 dependency.
- The custom installer is unsigned.

## Project Status

Experimental / Pre-release

The individual modifications have been successfully tested on the hardware listed above. The complete installer has been compiled but has not yet been validated through a clean installation.

## Credits

All credit for the original applications belongs to their respective developers and contributors:

- Chroma Control
- OpenRGB
- PawnIO
- Razer Chroma

This project is unofficial and is not affiliated with or endorsed by the original developers.

## Licensing

Original third-party components remain subject to their respective licenses.

## Feedback

Bug reports, suggestions and contributions are welcome.

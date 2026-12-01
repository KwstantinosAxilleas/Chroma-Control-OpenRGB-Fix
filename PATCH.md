# Technical Patch Documentation

## Overview

This document describes the modifications made to
Chroma Control 1.0.0-dev1 to support OpenRGB 1.1.

## Modified Assembly

- File: ChromaControl.SDK.OpenRGB.dll
- Assembly version: 1.0.6.0
- Target framework: .NET 8
- Modification tool: dnSpyEx

## Modified Method

Namespace:

    ChromaControl.SDK.OpenRGB.Internal

Class:

    OpenRGBManager

Method:

    FindExecutablePath()

## Original Behavior

The original method resolves the executable path
of the legacy bundled OpenRGB backend:

    ChromaControl.OpenRGB.exe

## Patched Behavior

The modified method returns the path of the newer
OpenRGB installation.

Equivalent C# implementation:

    private string FindExecutablePath()
    {
        return @"C:\Program Files\OpenRGB\OpenRGB.exe";
    }

The actual modification was performed directly in IL.

Modified IL instructions:

    ldstr "C:\\Program Files\\OpenRGB\\OpenRGB.exe"
    ret

## SDK Communication

The existing communication implementation was retained.

- Host: 127.0.0.1
- Port: 22742
- Protocol version requested by Chroma Control: 4

No changes were made to the SDK packet implementation.

## Driver Migration

The newer OpenRGB backend uses PawnIO for hardware access.

The vulnerable WinRing0 driver is not required in the
tested configuration.

## Elevated Startup

Windows Task Scheduler is configured to launch:

    ChromaControl.Service.exe

Configuration:

- Trigger: At user logon
- Run level: Highest
- Logon type: Interactive
- Multiple instances: IgnoreNew
- Execution time limit: Unlimited

Elevated execution resolved DDR5 RGB detection
on the tested system.

## Detector Configuration

Disabling Razer-specific detectors alone was insufficient
to prevent duplicate keyboard detection.

Debug logging identified the generic detector:

    HID LampArray Device

Disabling this detector resolved the duplicate detection
of the Razer BlackWidow V3 on the tested system.

## Verification

Successfully tested:

- GPU RGB synchronization
- DDR5 RAM RGB synchronization
- Motherboard RGB synchronization
- ARGB fan synchronization
- Razer Chroma Studio integration
- Independent Razer keyboard control through Synapse

## Known Limitations

- The OpenRGB executable path is currently hardcoded.
- Disabling HID LampArray may affect other compatible devices.
- Future Chroma Control updates may overwrite the patched DLL.
- Compatibility with other hardware remains unverified.
- Complete installer validation is pending.

## Future Improvements

- Dynamic OpenRGB executable path resolution.
- Native integration of the updated OpenRGB backend.
- Configurable HID LampArray detection.
- Improved privilege management.
- Automated installation and compatibility testing.

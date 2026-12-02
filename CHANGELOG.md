# Changelog

All notable changes to this project will be documented here.

## [Unreleased]

- Delay elevated startup by 30 seconds after Windows sign-in.
- Reuse compatible startup tasks and report task configuration failures.
- Remove local Chroma Control settings, logs, and the database on uninstall.
- Handle OpenRGB MSI restart requests and generate a SHA-256 checksum for the installer.

## [1.0.0-beta.1] - 2026-12-01

### Added
- OpenRGB 1.1 backend integration (build 8e16de2).
- PawnIO 2.2.0.0 integration.
- All-in-one Windows x64 installer.
- Automated elevated background startup via Task Scheduler.
- Installation and removal PowerShell scripts.
- Inno Setup 6 and 7 build support.

### Fixed
- GPU detection on ASUS ROG STRIX RTX 5070 Ti.
- DDR5 RGB RAM detection with elevated privileges.
- Motherboard and ARGB fan synchronization.
- Duplicate Razer keyboard detection by disabling HID LampArray.
- OpenRGB executable path resolution.

### Changed
- Replaced the legacy bundled OpenRGB backend.
- Configured ChromaControl.Service.exe for background startup.
- Updated hardware detector configurations.

### Security
- Removed the dependency on the vulnerable WinRing0 driver
  in the tested configuration.
- No Windows Defender exclusions required.
- No UAC modifications required.

### Known Limitations
- Unofficial and unsigned installer.
- Clean installation and uninstallation not yet validated.
- Compatibility with other hardware configurations is unverified.
- Future upstream updates may overwrite the modifications.
- Redistribution and configuration privacy review pending.

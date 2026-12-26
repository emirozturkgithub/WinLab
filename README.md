# WinLab

WinLab (`v0.1.0-beta`) is a Windows 10 and Windows 11 desktop utility written in PowerShell 5.1 and WPF. It groups 519 reversible system tweaks, 8 specialized tool hubs, an offline Windows ISO builder, and a command-line profile runner into a single script or executable with no external runtime dependencies.

[Documentation](https://emirozturkgithub.github.io/WinLab/) | [Releases](https://github.com/emirozturkgithub/WinLab/releases) | [License](LICENSE)

## Beta notice

WinLab is in early beta. It modifies the Windows Registry, system services, network configuration, disk storage, and Windows installation images. Create a system restore point and back up important data before making changes. The software is provided as-is under the MIT License, and the author is not responsible for data loss or system issues.

## Quick start

Download `WinLab.exe` from the [Releases](https://github.com/emirozturkgithub/WinLab/releases) page, or clone this repository and run `WinLab.bat`. Both launch with administrator rights and keep the live PowerShell console open (`-NoExit`) so every registry and service change stays visible.

To build from source:

```powershell
# Compile dist\winlab.ps1 and run PowerShell 5.1 AST checks
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Compile.ps1

# Build dist\WinLab.exe with the embedded icon and UAC manifest
.\ExeOlustur.bat
```

## Silent CLI usage

Profiles can be tested, applied, or reverted from a terminal without opening the GUI (exit code `0` on success, `1` on error):

```bat
WinLab.bat -Profile "profile.json" -Silent -DryRun
WinLab.bat -Profile "profile.json" -Silent -Mode Apply
WinLab.bat -Profile "profile.json" -Silent -Mode Apply -NoRestorePoint
WinLab.bat -Profile "profile.json" -Silent -Mode Undo
```

You can also pass `-Profile "profile.json"` to `dist\WinLab.exe` to open the GUI with that profile preselected.

## What is inside

The main window covers 519 reversible tweaks across 14 categories (privacy, interface, services, apps, GPU, security, network, performance, browsers, gaming, storage, scheduled tasks, power, and maintenance), plus a custom tweak builder. Before applying anything, WinLab can compare live registry and service values against target values, take a session snapshot for rollback, and detect tweaks that Windows Update turned back on. It also includes a `Ctrl+K` command palette, a hardware check, 4 themes, and Turkish and English UI languages.

Alongside the main tweak list, WinLab includes 8 dedicated hubs:

| Hub | Tabs | Scope |
| --- | --- | --- |
| ISO Studio | 4 | Official ISO SHA-256 verification, offline DISM WIM/ESD cleanup, `autounattend.xml` generation, driver injection, and bootable ISO builds |
| Setup and Driver Hub | 5 | Winget app installs and updates, `pnputil` driver backup and restore, runtime checks (VC++, DirectX, .NET), and Windows Update driver locks |
| Diagnostics and Health | 13 | Hardware and XMP info, SMART status, battery reports, BSOD minidumps, before/after benchmarks, event log translation, Modern Standby drain, RAM leak tracking, and ghost device removal |
| Privacy and Network Security | 14 | Privacy score, app permissions, unsigned binary and SHA-256 checks, firewall rules, DoH DNS, network profiles, hosts blocking, USB history, failed logins (`4625`), WMI/IFEO persistence scans, open ports, Wi-Fi channels, and MTR/bufferbloat tests |
| Storage and Disk Cleaner | 9 | Cache, shader, and WinSxS cleanup, SHA-256 duplicate finder, leftover app folder scanner, `C:` to `D:` junction mover, Restart Manager file unlocker, and WSL2/Docker `.vhdx` compaction |
| Recovery and Desktop Tools | 10 | Quick repair actions, context menu editor, audio ducking, Bluetooth battery and USB suspend, monitor refresh rate with 15-second rollback, desktop layout backup, window opacity/pinning, and OEM/BitLocker key backup |
| Gaming and Hardware Lab | 8 | Pre-game turbo presets, NIC and latency settings, per-exe DPI/FSO/Defender rules, save backups, CPU boost limits, mouse polling rate tester, and dead pixel tester |
| System Managers | 8 | Setup wizard, AppX removal, startup items, services, scheduled tasks, memory cleaner, Windows Update controls, and DISM component cleanup |

## Auto-updater

Update checks read `config\update.json` and fetch the configured `release-manifest.json`. Before replacing `dist\winlab.ps1`, the updater verifies the downloaded file against a 64-character SHA-256 hash and runs a PowerShell 5.1 AST parse check while keeping a local backup of the previous script.

## Requirements

- Windows 10 or Windows 11
- Windows PowerShell 5.1 and .NET Framework 4.x (included with Windows)
- Administrator privileges

## Author and license

Created by Emir Öztürk ([github.com/emirozturkgithub](https://github.com/emirozturkgithub)). Released under the [MIT License](LICENSE).

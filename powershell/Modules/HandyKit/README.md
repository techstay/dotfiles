# HandyKit

A personal PowerShell utility toolkit providing convenient cmdlets and functions for Windows administration, network tweaks, and development workflows.

## Features

- **System & Administration**:
  - `Set-ConsoleCodePageUtf8`: Configure Windows Command Processor to default to UTF-8 (`chcp 65001`).
  - `Set-NtpServer`: Set system NTP time server (Microsoft, NTSC, Aliyun, Apple).
  - `Switch-Win11ContextMenu`: Toggle between Windows 11 modern context menu and classic context menu.
  - `Optimize-SystemService`: Stop unwanted background services and disable automatic startup.
  - `Get-DotnetVersion`: Detect installed .NET Framework and modern .NET runtimes.
  - `Add-AutoStartTask` (`Register-AutoStartTask`): Register scheduled tasks to run PowerShell scripts silently on logon.
- **Network**:
  - `Set-IPProfile` (`Set-NetworkProfile`): Quick IP/gateway/DNS profile switcher (`-OpenWRT`, `-Mine`, or `-Dhcp`).
  - `Set-IPConfig`: Low-level network adapter IP, gateway, and DNS configuration cmdlet with automatic adapter detection.
  - `Set-PublicDns`: Quick DNS switcher supporting Aliyun, DNSPod, 114DNS, or DHCP restore.
  - `Get-ProgramsWithPorts` (`Get-ListeningPort`): Inspect active listening TCP ports and resolve bound process names.
- **Workflow & Productivity**:
  - `Remove-ToRecycleBin`: Safely remove files and folders by sending them to Windows Recycle Bin.
  - `Invoke-ScoopCleanup`: Purge old package versions and cache in Scoop.
  - `Set-GradleEnvironment`: Set user `GRADLE_OPTS` to UTF-8.
  - `Get-GenshinGacha`, `Get-ZZZGacha`, `Get-StarRailGacha`: Game wish history inspection scripts.

## Installation

Managed via dotfiles with `mise dot apply` to link into `$env:PSModulePath`:

- Windows: `~/Documents/PowerShell/Modules/HandyKit`

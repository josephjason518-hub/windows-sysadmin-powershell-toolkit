# windows-sysadmin-powershell-toolkit
Lightweight Windows PowerShell automation toolkit for real-time RAM/CPU optimization, automated folder backups, and background service watchdog monitoring.
# Windows SysAdmin PowerShell Toolkit

A zero-dependency PowerShell 5.1+ automation suite designed for low-overhead Windows administration, memory diagnostics, scheduled ZIP backups, and self-healing service monitoring.

## Key Features
- **Memory & Process Diagnostics (`-Mode Optimize`):** Forces .NET garbage collection and audits top memory-consuming processes without third-party bloatware.
- **Automated Timestamped Backups (`-Mode Backup`):** Compresses target project directories into dated `.zip` archives automatically.
- **Self-Healing Service Watchdog (`-Mode Watchdog`):** Continuously monitors critical Windows services, auto-restarts failed services, and dispatches instant Discord webhook notifications.

## Usage
```powershell
# Run memory audit & cleanup
.\toolkit.ps1 -Mode Optimize

# Create a timestamped backup archive
.\toolkit.ps1 -Mode Backup -SourcePath "C:\Projects"

# Monitor a critical service with Discord webhook alerts
\$env:DISCORD_WEBHOOK_URL="https://discord.com..."
.\toolkit.ps1 -Mode Watchdog -ServiceName "W32Time"

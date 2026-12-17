<#
.SYNOPSIS
    Windows SysAdmin & Performance Automation Toolkit
.DESCRIPTION
    Provides lightweight RAM/process optimization, automated timestamped backups,
    and continuous service health monitoring with Discord webhook alerting.
#>

param(
    [ValidateSet("Optimize", "Backup", "Watchdog")]
    [string]$Mode = "Optimize",
    [string]$SourcePath = "$env:USERPROFILE\Desktop\Projects",
    [string]$BackupRoot = "$env:USERPROFILE\Backups",
    [string]$ServiceName = "Spooler",
    [string]$WebhookUrl = $env:DISCORD_WEBHOOK_URL
)

function Send-Alert {
    param([string]$Message)
    Write-Host "[ALERT] $Message" -ForegroundColor Yellow
    if ($WebhookUrl) {
        $payload = @{ content = "**[SysAdmin Toolkit]** $Message" } | ConvertTo-Json
        try {
            Invoke-RestMethod -Uri $WebhookUrl -Method Post -Body $payload -ContentType "application/json" | Out-Null
        } catch {
            Write-Warning "Webhook delivery failed: $_"
        }
    }
}

function Invoke-MemoryOptimize {
    $before = [math]::Round((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB, 2)
    Write-Host "Free RAM before cleanup: $before GB" -ForegroundColor Cyan

    [System.GC]::Collect()
    [System.GC]::WaitForPendingFinalizers()

    Get-Process | Where-Object { $_.WorkingSet64 -gt 150MB -and $_.ProcessName -notin @("explorer", "svchost", "System") } |
        Sort-Object WorkingSet64 -Descending |
        Select-Object -First 5 ProcessName, @{Name="RAM_MB";Expression={[math]::Round($_.WorkingSet64 / 1MB, 1)}} |
        Format-Table -AutoSize

    $after = [math]::Round((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB, 2)
    Write-Host "Free RAM after cleanup: $after GB" -ForegroundColor Green
}

function Invoke-AutomatedBackup {
    if (-not (Test-Path $SourcePath)) {
        Write-Warning "Source path not found: $SourcePath"
        return
    }
    if (-not (Test-Path $BackupRoot)) {
        New-Item -ItemType Directory -Path $BackupRoot -Force | Out-Null
    }
    $stamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $zipFile = Join-Path $BackupRoot "Backup_$stamp.zip"
    Compress-Archive -Path "$SourcePath\*" -DestinationPath $zipFile -Force
    Write-Host "Backup archive created: $zipFile" -ForegroundColor Green
}

function Start-ServiceWatchdog {
    Write-Host "Monitoring service '$ServiceName' every 60 seconds..." -ForegroundColor Cyan
    while ($true) {
        $svc = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
        if ($svc -and $svc.Status -ne "Running") {
            Send-Alert "Service '$ServiceName' stopped on $env:COMPUTERNAME. Attempting restart..."
            Start-Service -Name $ServiceName -ErrorAction SilentlyContinue
        }
        Start-Sleep -Seconds 60
    }
}

switch ($Mode) {
    "Optimize" { Invoke-MemoryOptimize }
    "Backup"   { Invoke-AutomatedBackup }
    "Watchdog" { Start-ServiceWatchdog }
}

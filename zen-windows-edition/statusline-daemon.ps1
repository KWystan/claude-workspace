#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Background updater for Claude Code status line cache.
.DESCRIPTION
    Spawns a hidden PowerShell process that polls the statusline input file
    every 2 seconds and recomputes the cache. Managed by Claude Code session hooks.
    Usage: .\statusline-daemon.ps1 start | stop | restart
#>
param([string]$Action = "start")

$CACHE_DIR   = "$env:USERPROFILE\.claude"
$CACHE_FILE  = "$CACHE_DIR\.statusline.cache"
$INPUT_FILE  = "$CACHE_DIR\.statusline.input"
$PID_FILE    = "$CACHE_DIR\.statusline.pid"
$DAEMON_PS1  = "$CACHE_DIR\.daemon-runner.ps1"
$STATUSLINE  = "$PSScriptRoot\statusline.ps1"

function New-DaemonScript {
    $content = @'
$CacheDir   = '<CACHE_DIR>'
$CacheFile  = '<CACHE_FILE>'
$InputFile  = '<INPUT_FILE>'
$Statusline = '<STATUSLINE>'
while ($true) {
    if (Test-Path $InputFile -PathType Leaf) {
        $content = Get-Content $InputFile -Raw -ErrorAction SilentlyContinue
        if ($content) {
            $env:CLAUDE_CODE_STATUSLINE_CACHE = "1"
            Remove-Item $CacheFile -Force -ErrorAction SilentlyContinue
            & $Statusline
        }
    }
    Start-Sleep -Seconds 2
}
'@
    $content = $content.Replace('<CACHE_DIR>', $CACHE_DIR)
    $content = $content.Replace('<CACHE_FILE>', $CACHE_FILE)
    $content = $content.Replace('<INPUT_FILE>', $INPUT_FILE)
    $content = $content.Replace('<STATUSLINE>', $STATUSLINE)
    Set-Content -Path $DAEMON_PS1 -Value $content -Force
}

function Start-Daemon {
    if (Test-Path $PID_FILE) {
        $daemonPid = Get-Content $PID_FILE -Raw
        $proc = Get-Process -Id $daemonPid -ErrorAction SilentlyContinue
        if ($proc) { Write-Warning "Daemon already running (PID $daemonPid)"; return }
    }
    $null = New-Item -ItemType Directory -Path $CACHE_DIR -Force
    New-DaemonScript
    $proc = Start-Process -WindowStyle Hidden -FilePath "powershell.exe" `
        -ArgumentList "-NoProfile", "-File", $DAEMON_PS1 -PassThru
    $proc.Id | Set-Content -Path $PID_FILE -Force
    Write-Output "Status line daemon started (PID $($proc.Id))"
}

function Stop-Daemon {
    if (Test-Path $PID_FILE) {
        $daemonPid = Get-Content $PID_FILE -Raw
        $proc = Get-Process -Id $daemonPid -ErrorAction SilentlyContinue
        if ($proc) { Stop-Process -Id $daemonPid -Force }
        Remove-Item $PID_FILE -Force -ErrorAction SilentlyContinue
        Write-Output "Status line daemon stopped"
    }
}

switch ($Action.ToLower()) {
    "stop"    { Stop-Daemon }
    "restart" { Stop-Daemon; Start-Daemon }
    "start"   { Start-Daemon }
    default   { Start-Daemon }
}

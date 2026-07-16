<#
.SYNOPSIS
    Idempotent installer for agentic-config Windows Edition.
.DESCRIPTION
    Sets up Claude Code agentic workflow helpers for Windows:
    - PowerShell profile integration
    - Claude Code settings.json (status line + session hooks)
    - Slash commands
    - Clipboard helper
    - Optional Windows Terminal workspace profile guidance
#>

$ErrorActionPreference = "Stop"
$REPO = $PSScriptRoot
$SETTINGS = "$env:USERPROFILE\.claude\settings.json"

function Write-Step { Write-Host "[+] $args" -ForegroundColor Green }
function Write-Warn { Write-Host "[!] $args" -ForegroundColor Yellow }

# ================================================================
# 1. PowerShell Profile Integration
# ================================================================
$profileDir = Split-Path -Parent $PROFILE
if (-not (Test-Path $profileDir)) { New-Item -ItemType Directory -Path $profileDir -Force | Out-Null }

$sourceLine = ". ""$REPO\profile.ps1""  # agentic-config"
if (Test-Path $PROFILE) {
    $matched = Select-String -Path $PROFILE -Pattern '# agentic-config' -SimpleMatch -Quiet
    if (-not $matched) {
        Add-Content -Path $PROFILE -Value "`n`n# agentic-config (Windows Terminal / Claude helpers)`n$sourceLine"
        Write-Step "Appended source line to `$PROFILE"
    } else {
        Write-Step "PowerShell profile already sources agentic-config"
    }
} else {
    Set-Content -Path $PROFILE -Value "# PowerShell profile`n$sourceLine"
    Write-Step "Created `$PROFILE with agentic-config source line"
}

# ================================================================
# 2. Claude Code settings.json merge
# ================================================================
$settingsDir = Split-Path $SETTINGS -Parent
$null = New-Item -ItemType Directory -Path $settingsDir -Force

# Helper: convert a PSObject (from ConvertFrom-Json) to a mutable hashtable
function ConvertTo-Hashtable($obj) {
    if ($null -eq $obj) { return @{} }
    if ($obj -is [hashtable]) { return $obj }
    if ($obj -is [bool] -or $obj -is [int] -or $obj -is [string] -or $obj -is [array]) { return $obj }
    $hash = @{}
    $obj.PSObject.Properties | ForEach-Object { $hash[$_.Name] = (ConvertTo-Hashtable $_.Value) }
    return $hash
}

# Load existing settings into a mutable hashtable
$config = @{}
if (Test-Path $SETTINGS) {
    Copy-Item $SETTINGS "$SETTINGS.bak.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    $config = ConvertTo-Hashtable (Get-Content $SETTINGS -Raw | ConvertFrom-Json)
}

# Set statusLine
$config.statusLine = @{
    type    = "command"
    command = "powershell.exe"
    args    = @("-NoProfile", "-File", "$REPO\statusline.ps1")
    padding = 0
}

# Set hooks
$hooks = @{}
if ($config.ContainsKey("hooks")) { $hooks = $config.hooks }
$hooks.SessionStart = @(@{
    hooks = @(@{ type = "command"; command = "powershell.exe"; args = @("-NoProfile", "-File", "$REPO\statusline-daemon.ps1", "start") })
})
$hooks.Stop = @(@{
    hooks = @(@{ type = "command"; command = "powershell.exe"; args = @("-NoProfile", "-File", "$REPO\statusline-daemon.ps1", "stop") })
})
$config.hooks = $hooks

# Write back (ConvertTo-Json handles nested hashtables)
$config | ConvertTo-Json -Depth 10 | Set-Content $SETTINGS -Force
Write-Step "Merged statusLine + hooks into $SETTINGS"

# ================================================================
# 3. Slash Commands
# ================================================================
$userCmdDir = "$env:USERPROFILE\.claude\commands"
$null = New-Item -ItemType Directory -Path $userCmdDir -Force

$srcCmdDir = Join-Path (Join-Path $REPO ".claude") "commands"
if (Test-Path $srcCmdDir) {
    Get-ChildItem "$srcCmdDir\*.md" | ForEach-Object {
        $dst = Join-Path $userCmdDir $_.Name
        if (-not (Test-Path $dst)) {
            Copy-Item $_.FullName $dst
            Write-Step "Installed slash command: $($_.Name)"
        } else {
            Write-Warn "Slash command already exists: $($_.Name) (skipped)"
        }
    }
}

# ================================================================
# 4. Clipboard helper at stable path
# ================================================================
$claudeBin = "$env:USERPROFILE\.claude\bin"
$null = New-Item -ItemType Directory -Path $claudeBin -Force
$clipSrc = Join-Path (Join-Path $REPO "bin") "clip.ps1"
$clipDst = "$claudeBin\clip.ps1"
if (-not (Test-Path $clipDst)) {
    Copy-Item $clipSrc $clipDst
    Write-Step "Copied clipboard helper to $clipDst"
} else {
    Write-Warn "clip.ps1 already exists at $clipDst (skipped)"
}

# ================================================================
# 5. Summary
# ================================================================
Write-Host @"

=== Installation Complete ===

Next steps:
  1. Reload your PowerShell profile:
       . `$PROFILE
  2. Launch a Claude workspace:
       t
  3. Start Claude Code (status bar + /smell command will be available)

Optional: See WINDOWS_TERMINAL.md for additional Windows Terminal integration.

"@ -ForegroundColor Cyan

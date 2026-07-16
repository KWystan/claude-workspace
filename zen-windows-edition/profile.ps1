# agentic-config shell pieces (Windows Edition)
# Source of truth: this repo's profile.ps1
# Add to your PowerShell $PROFILE via: . "C:\path\to\profile.ps1"

# --- Vi mode for PSReadLine ---
Set-PSReadLineOption -EditMode Vi

# --- Disable Ctrl-S terminal freeze (equivalent of stty -ixon) ---
[console]::TreatControlCAsInput = $false

# Path to the run-claude wrapper script (relative to this profile.ps1)
# $MyInvocation is used because $PSCommandPath breaks in dot-sourced scripts.
$script:RunClaude = Join-Path (Split-Path $MyInvocation.MyCommand.Path) "bin\run-claude.ps1"

# --- t() / cwork: Launch 4-pane Claude Code workspace ---
function t {
    <#
    .SYNOPSIS
        Launches Windows Terminal with a 2x2 grid of Claude Code panes.
    .DESCRIPTION
        Creates a 4-pane layout:
            Default Effort | Medium Effort
            Default Effort | Low Effort
        Each pane runs Claude Code (via bin\run-claude.ps1 wrapper).
        After exit, the pane stays as a shell.
        Requires Windows Terminal (wt.exe) and Claude Code in PATH.
    .PARAMETER Dir
        Directory to launch in (defaults to current directory).
    .PARAMETER NoMoveFocus
        Skip move-focus commands (for older Windows Terminal versions).
        Creates a simpler 2-pane vertical split instead.
    .EXAMPLE
        t
        t C:\Projects\my-app
        t -NoMoveFocus
    #>
    param(
        [string]$Dir = $PWD.ProviderPath,
        [switch]$NoMoveFocus
    )

    if (-not (Get-Command fcc-claude -ErrorAction SilentlyContinue)) {
        Write-Warning "fcc-claude not found in PATH. Install fast-context-claude first."
        return
    }
    if (-not $script:RunClaude -or -not (Test-Path $script:RunClaude)) {
        Write-Warning "run-claude.ps1 wrapper not found at: $script:RunClaude"
        return
    }

    $escDir = $Dir -replace '"', '\"'
    $wrapper = $script:RunClaude -replace '"', '\"'

    if ($NoMoveFocus) {
        # Simple 2-pane vertical split (works on all WT versions)
        $wtCmd = 'new-tab --title "Claude-Cwork" -d "' + $escDir + '" '
        $wtCmd += 'powershell -NoExit -File "' + $wrapper + '" -Dir "' + $escDir + '"'
        $wtCmd += ' ; split-pane -V -d "' + $escDir + '" '
        $wtCmd += 'powershell -NoExit -File "' + $wrapper + '" -Dir "' + $escDir + '" -Effort medium'
        Start-Process wt -ArgumentList $wtCmd
        Write-Output "Launched 2-pane Claude workspace (use Alt+Shift+D/H to split further)"
        return
    }

    # ── 4-pane 2x2 grid ────────────────────────────────────────────
    # Step 1: Open initial tab with the left pane (default effort)
    Write-Output "Opening Claude workspace..."
    Start-Process wt -ArgumentList @(
        'new-tab', '--title', 'Claude-Cwork', '-d', $Dir,
        'powershell', '-NoExit', '-File', $wrapper, '-Dir', $Dir
    )
    Start-Sleep 1.5

    # Step 2: Split vertically to create the right pane (medium effort)
    Start-Process wt -ArgumentList @(
        '-w', '0', 'split-pane', '-V', '-d', $Dir,
        'powershell', '-NoExit', '-File', $wrapper, '-Dir', $Dir, '-Effort', 'medium'
    )
    Start-Sleep 1

    # Step 3: Move focus left, split horizontally → bottom-left (default)
    Start-Process wt -ArgumentList @('-w', '0', 'move-focus', 'left')
    Start-Sleep 0.5
    Start-Process wt -ArgumentList @(
        '-w', '0', 'split-pane', '-H', '-d', $Dir,
        'powershell', '-NoExit', '-File', $wrapper, '-Dir', $Dir
    )
    Start-Sleep 1

    # Step 4: Move focus right, split horizontally → bottom-right (low)
    Start-Process wt -ArgumentList @('-w', '0', 'move-focus', 'right')
    Start-Sleep 0.5
    Start-Process wt -ArgumentList @(
        '-w', '0', 'split-pane', '-H', '-d', $Dir,
        'powershell', '-NoExit', '-File', $wrapper, '-Dir', $Dir, '-Effort', 'low'
    )

    Write-Output "Launched Claude Cwork workspace in Windows Terminal"
}

Set-Alias -Name cwork -Value t

# --- Quick alias: reload profile ---
function reload-profile { . $PROFILE }

# --- Clipboard helper path (for manual use) ---
$script:ClipHelper = "$PSScriptRoot\bin\clip.ps1"

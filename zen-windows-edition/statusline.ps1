#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Claude Code status line generator (Windows Edition).
.DESCRIPTION
    Reads Claude Code session JSON from stdin and outputs a compact status line:
    model | git-branch [context-bar] percentage% (in+out/max)
    Designed to be invoked as a Claude Code statusLine command.
#>
$raw = [Console]::In.ReadToEnd()
if (-not $raw) {
    $cache = "$env:USERPROFILE\.claude\.statusline.cache"
    if (Test-Path $cache) { $raw = Get-Content $cache -Raw -ErrorAction SilentlyContinue }
}
if (-not $raw) { return }

try { $data = $raw | ConvertFrom-Json } catch { return }

# --- Model slug ---
$model = if ($data.model.display_name) {
    $m = $data.model.display_name -replace '^Claude ', '' -replace '\(.*?\)', ''
    $m.Trim().ToLower() -replace '\s+', '-'
} else { "claude" }

# --- Git branch (with worktree detection) ---
$gitBranch = ""
try {
    $branch = git rev-parse --abbrev-ref HEAD 2>$null
    $gitDir = git rev-parse --git-dir 2>$null
    $commonDir = git rev-parse --git-common-dir 2>$null
    if ($branch) {
        $suffix = if ($commonDir -and $commonDir -ne $gitDir) { " (+worktree)" } else { "" }
        $gitBranch = " $branch$suffix"
    }
} catch {}

# --- Context-window progress bar ---
$ctxSize    = $data.context_window_size
$inTokens   = $data.total_input_tokens
$outTokens  = $data.total_output_tokens
$usedPct    = $data.used_percentage
$contextLine = ""

if ($ctxSize -and ($null -ne $usedPct)) {
    $width  = 20
    $filled = [Math]::Max(0, [Math]::Min($width, [Math]::Floor($usedPct / 100 * $width)))
    $empty  = $width - $filled
    $bar    = ("#" * $filled) + ("." * $empty)

    $max = if ($ctxSize -ge 1MB) { "{0:N0}M" -f ($ctxSize / 1MB) }
           elseif ($ctxSize -ge 1KB) { "{0:N0}K" -f ($ctxSize / 1KB) }
           else { "$ctxSize" }

    $contextLine = " $bar $([Math]::Round($usedPct))% ($inTokens+$outTokens/$max)"
}

Write-Output "$model |$gitBranch$contextLine"

# --- Cache for fast refresh (set by daemon) ---
if ($env:CLAUDE_CODE_STATUSLINE_CACHE -eq "1") {
    $cache = "$env:USERPROFILE\.claude\.statusline.cache"
    $null = New-Item -ItemType Directory -Path (Split-Path $cache -Parent) -Force
    $raw | Set-Content $cache -Force
}

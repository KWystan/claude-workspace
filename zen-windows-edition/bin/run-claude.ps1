<#
.SYNOPSIS
    Launch Claude Code with an optional effort level.
    Used internally by the t() workspace launcher.
.PARAMETER Effort
    Effort level: low, medium, high (optional).
.PARAMETER Dir
    Working directory for Claude (optional, defaults to current).
#>
param(
    [string]$Effort = "",
    [string]$Dir = ""
)

if ($Dir) { Set-Location $Dir }
if ($Effort) { $env:CLAUDE_CODE_EFFORT_LEVEL = $Effort }
fcc-claude

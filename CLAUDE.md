# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Zen Agentic Engineer Config (Windows Edition)** — a port of [AI-Engineer-Skool/zen-agentic-engineer-config](https://github.com/AI-Engineer-Skool/zen-agentic-engineer-config) to native Windows (PowerShell + Windows Terminal). It configures a multi-pane Claude Code workspace with a status line, Vi-mode shell, and utilities for efficient agentic development.

All project files live under `zen-windows-edition/`.

## Key Architecture

### PowerShell Profile (`profile.ps1`)
The entry point. Sets Vi mode (`Set-PSReadLineOption -EditMode Vi`), defines the `t()` function (aliased as `cwork`), and registers paths. The `t()` function launches a 2×2 grid of Windows Terminal panes, each running `claude` via `bin/run-claude.ps1` at different effort levels (default / medium / low).

### Claude Code Integration (`install.ps1`)
Idempotent installer that:
1. Appends `. "$PSScriptRoot\profile.ps1"` to `$PROFILE`
2. Merges status line + SessionStart/Stop hooks into `~/.claude/settings.json`
3. Copies slash commands from `.claude/commands/` to `~/.claude/commands/`
4. Copies clipboard helper to `~/.claude/bin/clip.ps1`

### Status Line (`statusline.ps1` + `statusline-daemon.ps1`)
- `statusline.ps1` — reads Claude Code session JSON from stdin, outputs a compact bar: `model | git-branch [ctx-bar] % (in+out/max)`. Features worktree detection.
- `statusline-daemon.ps1` — background polling process (every 2s) that caches session state so the status line renders without blocking. Managed by Claude Code session hooks (SessionStart → start, Stop → stop).

### Slash Commands (`.claude/commands/smell.md`)
- `/smell <target>` — 5-step code-smell review of git diff against a target branch (default: main): Ingest → Classify → Weight → Analyze → Report.

### Utilities
- `bin/clip.ps1` — stdin-to-clipboard (Windows equivalent of `pbcopy`/`xclip`)
- `bin/run-claude.ps1` — launches `claude` with optional `$env:CLAUDE_CODE_EFFORT_LEVEL` (low/medium/high)
- `WINDOWS_TERMINAL.md` — Windows Terminal settings, pane shortcuts, and recommended `settings.json` config

## Development Commands

```powershell
# Install/update the config on the current machine
.\zen-windows-edition\install.ps1

# Reload PowerShell profile after changing profile.ps1
. $PROFILE

# Launch a 4-pane Claude Code workspace (after installation)
t
t C:\Projects\my-app

# Test status line output (pipe sample JSON)
Get-Content .\zen-windows-edition\statusline.ps1   # view implementation
echo '{"model":{"display_name":"Claude Opus 4.8"},"context_window_size":200000,"total_input_tokens":50000,"total_output_tokens":10000,"used_percentage":30}' | pwsh .\zen-windows-edition\statusline.ps1

# Test daemon lifecycle
pwsh .\zen-windows-edition\statusline-daemon.ps1 start
pwsh .\zen-windows-edition\statusline-daemon.ps1 stop
```

### Testing Windows Terminal workspace layout (without install)
```powershell
. .\zen-windows-edition\profile.ps1
t .\zen-windows-edition
```

## Key Conventions

- **All paths in profile.ps1 are relative** — resolved via `$MyInvocation.MyCommand.Path` at dot-source time so it works from any `$PWD`
- **settings.json merge is non-destructive** — backs up existing settings with timestamp before writing
- **slap dashes** (`# ===...===`) separate each install step — all installer functions use this visual delimiter
- **No permanent daemon service** — statusline daemon is a hidden PowerShell process, managed entirely by Claude Code session hooks; dies with the session
- **`t()` supports `-NoMoveFocus` switch** — for Windows Terminal versions before v1.18 that lack `move-focus`
- **All scripts use `$ErrorActionPreference = "Stop"`** except where explicitly suppressed
- **`@{}` fallback pattern** — functions that accept optional objects default to `@{}` not `$null` to avoid null-value checks

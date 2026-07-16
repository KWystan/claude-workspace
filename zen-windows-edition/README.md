# Zen Agentic Engineer Config (Windows Edition)

A port of [AI-Engineer-Skool/zen-agentic-engineer-config](https://github.com/AI-Engineer-Skool/zen-agentic-engineer-config)
to native Windows — PowerShell + Windows Terminal.

## What's Adapted

| Original (macOS/Linux) | Windows Edition |
|------------------------|----------------|
| `install.sh` (bash) | `install.ps1` (PowerShell) |
| `shell.zsh` (ZSH profile) | `profile.ps1` (PowerShell `$PROFILE`) |
| `statusline.sh` (bash) | `statusline.ps1` (PowerShell) |
| `statusline-daemon.sh` (bash) | `statusline-daemon.ps1` (PowerShell background process) |
| `bin/clip` (pbcopy/xclip) | `bin/clip.ps1` (`Set-Clipboard`) |
| `tmux.conf` | See `WINDOWS_TERMINAL.md` |
| `jq` for JSON merge | Native `ConvertFrom-Json`/`ConvertTo-Json` |
| `.claude/commands/smell.md` | Unchanged (prompt-only markdown) |

## Quick Install

```powershell
# Clone or copy files, then:
cd path\to\zen-windows-edition
.\install.ps1
. $PROFILE
```

## Usage

```powershell
# Launch a 4-pane Claude workspace in Windows Terminal
t

# Or with a specific directory
t C:\Projects\my-app

# Both names work
cwork
```

## Requirements

- **Windows 10/11** with Windows Terminal
- **PowerShell 7+** (or PowerShell 5.1 with some feature limitations)
- **Claude Code** installed and in PATH
- **Git** installed and in PATH

## Credits

Original repo: [AI-Engineer-Skool/zen-agentic-engineer-config](https://github.com/AI-Engineer-Skool/zen-agentic-engineer-config)

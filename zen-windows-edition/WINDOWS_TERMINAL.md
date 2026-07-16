# Windows Terminal Configuration Guide

The original repo uses `tmux.conf` to configure tmux. On Windows, Windows Terminal
handles most of that functionality natively via its UI and settings.json.

## Quick Settings

| Feature | How to configure |
|---------|-----------------|
| **Mouse support** | Built-in — click to focus, drag to select |
| **Clipboard copy** | `Ctrl+C` copies selection; triple-click selects line |
| **Vi mode** | Handled by `profile.ps1` (`Set-PSReadLineOption -EditMode Vi`) |
| **Pane splits** | `Alt+Shift+D` (vertical), `Alt+Shift+-` (horizontal) |
| **Pane navigation** | `Alt+Arrow` to move between panes |
| **Pane resize** | `Alt+Shift+Arrow` |
| **Tab management** | `Ctrl+Tab` next tab, `Ctrl+Shift+Tab` previous |
| **History** | 50k lines by default (unlimited in PowerShell via `$PSReadLineOptions`) |

## Recommended Settings

Add to your Windows Terminal `settings.json` (`Ctrl+,` to open):

```jsonc
{
  "profiles": {
    "defaults": {
      "fontFace": "Cascadia Mono",
      "fontSize": 11,
      "useAcrylicInTabRow": true,
      "opacity": 95
    }
  },
  "actions": [
    // Quick copy (tmux-like behavior)
    { "command": { "action": "copy", "singleLine": false }, "keys": "ctrl+shift+c" },
    // Clear selection on escape
    { "command": { "action": "copy", "singleLine": true }, "keys": "enter" }
  ]
}
```

## 4-Pane Workspace

The `t` command in `profile.ps1` launches a 2×2 grid via `wt.exe`. It uses
`move-focus` to navigate between splits while building the layout:

```
┌──────────────────┬──────────────────┐
│  Pane 0          │  Pane 1          │
│  claude          │  claude          │
│  (default)       │  (medium effort) │
├──────────────────┼──────────────────┤
│  Pane 2          │  Pane 3          │
│  claude          │  claude          │
│  (default)       │  (low effort)    │
└──────────────────┴──────────────────┘
```

If `move-focus` doesn't work on your version of Windows Terminal (requires v1.18+),
build the layout manually: launch `wt`, then use `Alt+Shift+D` / `Alt+Shift+-` to
split panes and arrange them.

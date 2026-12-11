# 0x5zen Claude Status Line

A custom status line for [Claude Code](https://code.claude.com/docs/en/statusline) that runs on Windows (PowerShell), macOS, and Linux (bash + jq).

```
✻ Opus 5.5 · high | ctx: 42% | 📁 my-project | <branch-icon> main | ⏳ 5h: 18% (reset 2h 4m) | 📅 7d: 41% (reset 3d 4h)
```

| Segment | Shows |
|---|---|
| `✻ Opus 5.5` | Active model |
| `· high` | Effort level, in a different color per level (`max` is rainbow). Hidden when the model doesn't support effort |
| `ctx: 42%` | Share of the context window in use |
| `📁 my-project` | Working folder name |
| `main` | Git branch (`--` outside a git repo) |
| `5h: 18% (reset 2h 4m)` | 5-hour rate limit usage and time until it resets. Only for Pro/Max accounts, after the first response; `--` before that |
| `7d: 41% (reset 3d 4h)` | Weekly (7-day) rate limit usage and time until the weekly reset. Same conditions as 5h |

## Requirements

| | Windows | macOS / Linux |
|---|---|---|
| Script | [`statusline.ps1`](statusline.ps1) | [`statusline.sh`](statusline.sh) |
| Runtime | PowerShell 5.1 / 7 | bash + [`jq`](https://jqlang.org) (`brew install jq` / `sudo apt install jq`) |

On every OS:

- Git on `PATH` (for the branch name)
- A terminal with ANSI truecolor support (Windows Terminal, VS Code, iTerm2, most Linux terminals)
- The branch icon is the Powerline glyph `U+E0A0`; use a [Nerd Font](https://www.nerdfonts.com/) so it renders

## Install with a Claude Code agent

Open Claude Code and paste this prompt. On Windows:

```text
Install the custom status line from https://github.com/meryzennn/0x5zen-claude-status-line:
1. Download statusline.ps1 from that repo to ~/.claude/statusline.ps1 (the .claude folder in my home directory).
2. Read it before using it.
3. Add this to ~/.claude/settings.json without removing other settings:
   "statusLine": {
     "type": "command",
     "command": "powershell -NoProfile -ExecutionPolicy Bypass -File <absolute path to statusline.ps1, with forward slashes />",
     "refreshInterval": 60
   }
   If "statusLine" already exists, back up the old value and ask me before replacing it.
4. Test with: echo '{"model":{"display_name":"Test"}}' | powershell -NoProfile -ExecutionPolicy Bypass -File <that path>
```

On macOS / Linux:

```text
Install the custom status line from https://github.com/meryzennn/0x5zen-claude-status-line:
1. Make sure jq is installed (brew install jq / sudo apt install jq).
2. Download statusline.sh from that repo to ~/.claude/statusline.sh, read it, then chmod +x it.
3. Add this to ~/.claude/settings.json without removing other settings:
   "statusLine": { "type": "command", "command": "~/.claude/statusline.sh", "refreshInterval": 60 }
   If "statusLine" already exists, back up the old value and ask me before replacing it.
4. Test with: echo '{"model":{"display_name":"Test"}}' | ~/.claude/statusline.sh
```

The status line appears after Claude Code answers your next message (or after a restart).

## Manual install (macOS / Linux)

```bash
curl -fsSL https://raw.githubusercontent.com/meryzennn/0x5zen-claude-status-line/main/statusline.sh -o ~/.claude/statusline.sh
chmod +x ~/.claude/statusline.sh
```

Add to `~/.claude/settings.json`:

```json
"statusLine": {
  "type": "command",
  "command": "~/.claude/statusline.sh",
  "refreshInterval": 60
}
```

Test: `echo '{"model":{"display_name":"Test"}}' | ~/.claude/statusline.sh`. If it prints `status unavailable (install jq)`, install `jq` first.

## Manual install (Windows)

1. Download [`statusline.ps1`](statusline.ps1) to `C:\Users\<name>\.claude\statusline.ps1`.
2. Edit `C:\Users\<name>\.claude\settings.json` and add:

   ```json
   "statusLine": {
     "type": "command",
     "command": "powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/<name>/.claude/statusline.ps1",
     "refreshInterval": 60
   }
   ```

   `refreshInterval` (seconds) keeps the rate limit reset countdowns moving while Claude Code is idle.

3. Test:

   ```powershell
   '{"model":{"display_name":"Test"}}' | powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/<name>/.claude/statusline.ps1
   ```

   If it prints `status unavailable`, the script hit an error.

## Updating

Claude Code runs the copy in `~/.claude/`, not this repo. After pulling changes, copy the script there again; the status line picks it up on the next refresh.

## Customizing

- Effort colors: edit the `$colors` hashtable in `statusline.ps1`, or the color `case` near `effort_text` in `statusline.sh` (ANSI color codes).
- Segment order and content: edit the format string in the final `Write-Output` (PowerShell) or `printf` (bash).
- The PowerShell script also forwards the payload to `~/.orca/agent-hooks/claude-statusline.cmd` when that file exists (Orca integration). Without Orca, this step is skipped.

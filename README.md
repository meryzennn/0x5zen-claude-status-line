# 0x5zen Claude Status Line

Custom status line untuk [Claude Code](https://docs.claude.com/en/docs/claude-code/statusline) yang jalan di Windows (PowerShell), macOS, dan Linux (bash + jq).

```
✻ Opus 5.5 · high | ctx: 42% | 📁 my-project | <branch-icon> main | ⏳ 5h: 18% (reset 2h 4m) | 📅 7d: 41% (reset 3d 4h)
```

| Bagian | Isi |
|---|---|
| `✻ Opus 5.5` | Model aktif |
| `· high` | Effort level (warna beda per level, `max` pakai warna pelangi). Hilang kalau model tidak mendukung effort |
| `ctx: 42%` | Persentase context window yang terpakai |
| `📁 my-project` | Nama folder kerja |
| `main` | Branch git (`--` kalau bukan repo git) |
| `5h: 18% (reset 2h 4m)` | Pemakaian rate limit 5 jam dan sisa waktu reset. Hanya muncul untuk akun Pro/Max setelah respons pertama; sebelumnya `--` |
| `7d: 41% (reset 3d 4h)` | Pemakaian rate limit mingguan (7 hari) dan sisa waktu reset mingguan. Syarat sama dengan 5h |

## Kebutuhan

| | Windows | macOS / Linux |
|---|---|---|
| Script | [`statusline.ps1`](statusline.ps1) | [`statusline.sh`](statusline.sh) |
| Runtime | PowerShell 5.1 / 7 | bash + [`jq`](https://jqlang.org) (`brew install jq` / `sudo apt install jq`) |

Umum untuk semua OS:

- Git di `PATH` (untuk nama branch)
- Terminal yang mendukung ANSI truecolor (Windows Terminal, VS Code, iTerm2, kebanyakan terminal Linux)
- Icon branch memakai glyph Powerline (`U+E0A0`); pakai [Nerd Font](https://www.nerdfonts.com/) agar tampil benar

## Pasang lewat agent Claude Code

Buka Claude Code, lalu tempel prompt ini. Untuk Windows:

```text
Pasang custom status line dari https://github.com/meryzennn/0x5zen-claude-status-line:
1. Download statusline.ps1 dari repo itu ke ~/.claude/statusline.ps1 (folder .claude di home user saya).
2. Baca isinya dulu sebelum dipakai.
3. Tambahkan ke ~/.claude/settings.json tanpa menghapus setting lain:
   "statusLine": {
     "type": "command",
     "command": "powershell -NoProfile -ExecutionPolicy Bypass -File <path absolut ke statusline.ps1, pakai slash />",
     "refreshInterval": 60
   }
   Kalau sudah ada "statusLine", backup dulu nilai lamanya dan tanyakan saya sebelum mengganti.
4. Tes dengan: echo '{"model":{"display_name":"Test"}}' | powershell -NoProfile -ExecutionPolicy Bypass -File <path tadi>
```

Untuk macOS / Linux:

```text
Pasang custom status line dari https://github.com/meryzennn/0x5zen-claude-status-line:
1. Pastikan jq terpasang (brew install jq / sudo apt install jq).
2. Download statusline.sh dari repo itu ke ~/.claude/statusline.sh, baca isinya dulu, lalu chmod +x.
3. Tambahkan ke ~/.claude/settings.json tanpa menghapus setting lain:
   "statusLine": { "type": "command", "command": "~/.claude/statusline.sh", "refreshInterval": 60 }
   Kalau sudah ada "statusLine", backup dulu nilai lamanya dan tanyakan saya sebelum mengganti.
4. Tes dengan: echo '{"model":{"display_name":"Test"}}' | ~/.claude/statusline.sh
```

Status line muncul setelah Claude Code merespons pesan berikutnya (atau restart Claude Code).

## Pasang manual (macOS / Linux)

```bash
curl -fsSL https://raw.githubusercontent.com/meryzennn/0x5zen-claude-status-line/main/statusline.sh -o ~/.claude/statusline.sh
chmod +x ~/.claude/statusline.sh
```

Tambahkan ke `~/.claude/settings.json`:

```json
"statusLine": {
  "type": "command",
  "command": "~/.claude/statusline.sh",
  "refreshInterval": 60
}
```

Tes: `echo '{"model":{"display_name":"Test"}}' | ~/.claude/statusline.sh`. Kalau keluar `status unavailable (install jq)`, pasang `jq` dulu.

## Pasang manual (Windows)

1. Download [`statusline.ps1`](statusline.ps1) ke `C:\Users\<nama>\.claude\statusline.ps1`.
2. Edit `C:\Users\<nama>\.claude\settings.json`, tambahkan:

   ```json
   "statusLine": {
     "type": "command",
     "command": "powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/<nama>/.claude/statusline.ps1",
     "refreshInterval": 60
   }
   ```

   `refreshInterval` (detik) membuat countdown reset rate limit tetap jalan saat Claude Code idle.

3. Tes:

   ```powershell
   '{"model":{"display_name":"Test"}}' | powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/<nama>/.claude/statusline.ps1
   ```

   Kalau keluar `status unavailable`, ada error di script.

## Kustomisasi

- Warna effort: ubah hashtable `$colors` (kode warna ANSI).
- Urutan/isi segmen: ubah format string di baris `Write-Output` paling bawah.
- Warna effort di `statusline.sh`: ubah `case` kode warna di dekat `effort_text`.
- Script PowerShell juga meneruskan payload ke `~/.orca/agent-hooks/claude-statusline.cmd` kalau file itu ada (integrasi Orca). Kalau tidak pakai Orca, bagian ini otomatis dilewati.

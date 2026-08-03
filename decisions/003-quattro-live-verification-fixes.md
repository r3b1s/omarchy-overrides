# 003 Quattro Target Live Verification Fixes

## Context

During live Phase 5 verification on the target `insomni` (fresh vanilla Quattro 4.0.0.alpha, Hyprland 0.56.1), the `center-mfact-daemon` autostart path was found silently broken. The desktop appeared to load cleanly (`hyprctl configerrors` empty) while the daemon never ran.

## Root causes (two independent bugs)

1. **`nc` not installed.** The daemon read Hyprland's socket2 with `nc -U "$SOCKET"`, but `nc` is absent on the target (`command -v nc` empty). Stock Quattro's `omarchy-hyprland-monitor-watch` uses `socat -U - UNIX-CONNECT:...`, and `socat` is present.
2. **`~` not expanded in `hl.exec_cmd`.** `autostart.lua` launched the daemon with `hl.exec_cmd("~/.config/hypr/scripts/center-mfact-daemon")`. `hl.exec_cmd` runs via a shell that does not expand a leading `~` in that position, so the path never resolved. Stock uses `o.launch(...)` (uwsm-app) for long-lived daemons.

## Fixes

- `hypr/scripts/center-mfact-daemon`: `nc -U` → `socat -U - UNIX-CONNECT:"$SOCKET"` (the `-U` unidirectional flag is required; without it socat connects, immediately EOFs, and the daemon exits).
- `hypr/autostart.lua`: `hl.exec_cmd("~/.config/...")` → `hl.exec_cmd(o.launch("$HOME/.config/hypr/scripts/center-mfact-daemon"))`, matching stock Quattro's pattern for long-lived daemons (`o.launch` wraps in `uwsm-app --`).

## Verification

- `socat -U` daemon stays alive listening on socket2 (killed only by `timeout` signal 15).
- Spawned via `uwsm-app -- ...`, the daemon runs as an active user scope `app-Hyprland-center-mfact-daemon-*.scope`.
- `hyprctl configerrors` remains empty after reload.

Commits: `f67c8aa` (nc→socat), `c5329c8` (o.launch + `$HOME`), `2bbcdac` (socat `-U`).

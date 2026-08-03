# omarchy-overrides installation plan: fresh Omarchy Quattro 4.0 alpha

**Status:** complete 2026-08-03. Phases 0–2 approved and rehearsed on `dev3`; Phases 3–7 verified live on target `insomni` (fresh vanilla Quattro 4.0.0.alpha); Phase 8 docs/commit/push done. Install transaction `20260803T040846Z-6103` on target; `feat/quattro-native` at `2bbcdac`.
**Prepared:** 2026-08-02
**Override source:** `/home/pastk/repowise-workspace/repos/omarchy-overrides` at `fab62f7f571b4567c7df40b119b7cde051d8117b`
**Quattro reference:** `basecamp/omarchy` branch `quattro` at `12af188304793b65551b5c43d20f02961dc938a9` (`version` = `4.0.0.alpha`)  
**Local upstream checkout:** `/home/pastk/upstream/omarchy`

## 1. Objective

Build a lean Quattro-native dotfiles repository that preserves the user’s current intent without carrying forward obsolete implementation.

The only supported target state is a **fresh, vanilla Quattro installation**. Personal overrides are installed in small, reversible groups on top of packaged Quattro defaults. Nothing in `/usr/share/omarchy` is modified or replaced.

This is not an Omarchy 3.8.x → 4.x upgrade plan. It contains no legacy-state discovery, upgrade preflight, in-place conversion, old-home backup, or upgrade rollback procedure. If the target is not a fresh vanilla Quattro system, stop and reprovision it rather than extending the installer with migration logic.

Implementation follows this plan on a dedicated branch. No changes go to the target Arch/Omarchy machine before the off-host checks and disposable-VM rehearsal pass.

## 2. Decisions already made

1. **Retire Neowall completely.** Do not port its binaries, installer, state, tests, bindings, documentation, or `omarchy-theme-bg-set` command shadow.
2. **Keep the default Quattro native shell/bar.** Do not port the Waybar configuration, its layout, its modules, its opacity handling, or a custom `shell.json` during the initial install.
3. **Remove custom Firefox management.** Delete the tracked Firefox profiles/templates/policy, profile-specific bindings, setup/link scripts, and callers. Browser installation, default-browser selection, policies, profiles, and web-app behavior are outside this repository’s Quattro install.
4. **Remove `gifrecord`.** Use Quattro’s native screen-recording commands and menu; do not retain a GIF-specific wrapper or binding.
5. **Keep Quattro defaults loaded.** Do not set `omarchy_default_bindings = false` and replace the complete stock keymap.
6. **Audit before rebinding.** Every key that replaces a Quattro default must have an explicit `hl.unbind(...)`, a documented old/new meaning, and a live post-boot check.
7. **Use supported user seams only:**
   - `~/.config/hypr/*.lua`
   - `~/.config/omarchy/` for future user themes/hooks/plugins, but no initial shell override
   - ordinary application config paths under `~/.config/`
   - selected personal commands under `~/.local/bin/`
8. **Assume exactly one install baseline:** the default user state produced by a fresh Quattro installation. Do not add detection or compatibility branches for Omarchy 3.8.x, upgraded homes, partially applied overrides, or arbitrary existing dotfiles.
9. **Do not run the old automation:** `sync-configs`, `link-configs`, `omarchy-unlink`, `omarchy-relink`, `import-configs`, and `dots-setup` are unsafe or stale until replaced by one selective fresh-install setup path.
10. **Do not file the LLM Wiki page until this plan is reviewed and approved.**

## 3. Evidence summary

### 3.1 Current override repository

- Clean `main`, tracking `origin/main`.
- **293 tracked files**, of which 237 are text files, across 32 top-level entries.
- Largest active areas:
  - 59 files under `scripts/`
  - 53 custom backgrounds
  - 28 personal commands under `bin/`
  - 22 Hyprland files
  - 47 files across three Neovim profiles
  - 21 shell files
- Legacy override surfaces include Alacritty, Ghostty, tmux, UWSM, Voxtype, Waybar, custom Firefox profiles/policy, and the `omarchy-theme-bg-set` command. This inventory explains what must be retained or removed; it is not a target-state migration inventory.
- The repository README already warns that setup/install scripts are partially stale.

### 3.2 Quattro architecture relevant to this repository

- Production Omarchy is package-backed at `/usr/share/omarchy`; user-facing commands are installed under `/usr/bin`.
- `~/.local/share/omarchy` becomes a compatibility symlink, not an editable git checkout.
- Config defaults are seeded through `/etc/skel`; packaged resync sources live under `/usr/share/omarchy/config`.
- Hyprland user configuration is Lua and loads packaged defaults through `default.hypr.omarchy`.
- Current theme state moved from `~/.config/omarchy/current/` to `~/.local/state/omarchy/current/`.
- The Quickshell process replaces Waybar, Walker/Elephant, Mako, SwayOSD, Hyprlock, Hypridle, Swaybg, and the old polkit agent.
- The stock Quattro bar already includes the functions previously assembled in the custom Waybar config: workspaces, clock, weather, updates, tray, Bluetooth, network, audio, monitor/power, dictation, screen recording, night-light, DND, and stay-awake indicators.
- Quattro has first-party commands for OSD (`omarchy osd`), notifications, menus, panels, themes, package management, and shell IPC.

### 3.3 Fresh-install contract that drives the plan

The installer/setup design may assume only the user files and services created by a fresh vanilla Quattro installation. Its contract is deliberately narrow:

- packaged Omarchy lives at `/usr/share/omarchy` and packaged commands under `/usr/bin`;
- the stock Quattro user config is the sole base for every rebase or delta;
- the setup path touches only an explicit allowlist of user-owned destinations;
- it never writes into package-owned paths or shadows packaged `omarchy-*` commands;
- it does not inspect, migrate, preserve, or reconcile Omarchy 3.8.x state;
- it does not install or configure Firefox profiles, Firefox policy, or Firefox web-app overrides;
- it does not install `gifrecord`; native Quattro screen recording remains unchanged;
- it fails closed if invoked on a target the user has not identified as fresh vanilla Quattro.

Consequences:

- Current repo files are not a safe drop-in onto vanilla Quattro.
- Each retained config must be rebased from the Quattro default or installed as a narrow post-default module.
- The current broad relink/setup scripts must be replaced, not taught to migrate historical states.

### 3.4 Verified Incus rehearsal capability

Read-only inspection of `dev3` confirms that it is a viable host for a repeatable Quattro test harness:

- Incus client/server 6.23 with both `lxc` and `qemu` drivers;
- KVM is available to the `dev` user through `incus-admin`;
- 8 host CPUs and 31 GiB RAM;
- Btrfs-backed `default` storage, which makes stopped-instance snapshots and restores copy-on-write;
- managed `incusbr0` networking;
- SPICE VGA consoles through `incus console <vm> --type=vga`;
- 43 GiB free after approved cleanup of unreferenced Nix store paths and existing Incus images;
- the official Quattro alpha4 ISO is 6,507,606,016 bytes (6.06 GiB).

The `images:` remote also publishes Arch virtual-machine images, but they are **not** the preferred golden base. The current public `https://omarchy.org/install` bootstrap targets `master`, the `quattro` branch has no `boot.sh`, and Quattro’s own documentation states that the ISO owns package installation, `/etc/skel` seeding, system setup, hardware setup, and first-user finalization. Building manually on an Arch cloud image would therefore test a reconstruction of Quattro rather than the same vanilla state produced for users.

The preferred base is an empty Incus VM installed from the official Quattro ISO. Two gates must be resolved before provisioning:

1. **Capacity:** re-check pool usage and reclaim or expand storage if there is not enough headroom for the 6.06 GiB ISO, the installed guest, one golden snapshot, test writes, and a safety margin. A sparse logical VM disk does not remove the physical-pool exhaustion risk.
2. **Installer console:** prove that the ISO installer is usable through the serial console or arrange an approved SPICE/VGA path. `dev3` exposes Incus only through its local Unix socket, so a VGA installer cannot be assumed reachable from this WebUI session. Do not expose the Incus API or alter host networking merely to solve this without separate approval.

## 4. Quattro install matrix

| Area | Current role | Quattro decision | Required work | Initial verification |
|---|---|---|---|---|
| `waybar/` | Custom bar layout and modules | **DELETE** | Remove both configs and all Waybar links, restarts, opacity writes, and bindings | Stock Quattro bar and panels work unchanged |
| `neowall/`, Neowall bins/install | Dual wallpaper backend | **DELETE** | Remove the whole subsystem, tests/docs/state integration, and core-command shadow | Stock `omarchy theme bg ...` and lock background work |
| `backgrounds/` | Per-theme static images | **KEEP** | Continue copying to `~/.config/omarchy/backgrounds/<theme>/` | Images appear in stock background selector |
| `hypr/hyprland.lua` | Manual Lua bootstrap/default loading | **REPLACE BASE** | Start from Quattro’s shipped entrypoint; use packaged bootstrap and `require("default.hypr.omarchy")`; load personal modules afterward | `hyprctl reload`; empty `hyprctl configerrors` |
| `hypr/bindings.lua` | Complete custom keymap | **REBASE** | Keep stock bindings enabled, set `omarchy_preinstalled_bindings = false` if the app set remains custom, then add only explicit unbind/rebind deltas | Source-derived key list plus live `omarchy menu keybindings --print` |
| `hypr/actions.lua` | Gap/border/layout/scale/i3 actions | **ADAPT** | Remove Waybar code; call Lua functions directly from bindings where possible; eliminate one-line wrapper binaries | Exercise every surviving action and reload twice |
| `hypr/autostart.lua` | mfact daemon and fcitx5 stop | **ADAPT** | Keep only behavior still needed after stock shell/fcitx5 supervision is observed; never replace stock autostart | Quickshell, fcitx5, monitor watcher, and user daemon state healthy |
| `hypr/input.lua` | Input settings and terminal touchpad scroll rules | **ADAPT** | Reapply settings after stock input; validate `scroll_touchpad` against installed Hyprland 0.56 stubs/docs | Touchpad, keyboard layout, terminal scrolling |
| `hypr/looknfeel.lua` | Zero-gap/square/translucent layout | **ADAPT** | Rebase values only; validate options such as `new_optimizations` rather than carrying comments forward | Visual comparison and clean config errors |
| `hypr/layouts.lua` | Master/scrolling behavior | **ADAPT** | Keep as a personal module after defaults; validate layout keys and mfact behavior | Master, scrolling, orientation cycle, special workspaces |
| `hypr/windows.lua` | Floating, opacity, special-workspace rules | **ADAPT** | Revalidate every matcher/rule against installed Hyprland docs; remove Gazelle/legacy-shell rules no longer used | Open representative apps and inspect workspace/floating behavior |
| `hypr/scripts/*` | mfact/resize/orientation/Voxtype helpers | **ADAPT** | Keep the four layout helpers if still needed; convert Voxtype submap commands to current Lua eval/IPC; remove SwayOSD calls | Shellcheck/bash syntax, live action tests, no orphan processes |
| missing soundboard files | Required by `bindings.lua` but gitignored/untracked | **DEFER** | Do not require or bind them until source/assets are intentionally restored and tracked appropriately | Config loads without the missing module |
| Alacritty | Full terminal config | **REBASE** | Start from Quattro config; keep font size `10.5` and wanted personal settings; use new theme state path and preserve Quattro CSI-u Shift/Alt-Shift Return encodings | Config parses; theme changes; Shift+Enter works through tmux/TUI |
| Ghostty | Full terminal config | **REBASE** | Start from Quattro config; keep wanted font/cursor/SSH/scroll settings; use new theme path and preserve Quattro CSI-u bindings | `ghostty +validate-config`, theme switch, SSH, key tests |
| tmux | Full custom keymap/theme | **REBASE** | Start from Quattro config; reapply C-b prefix, M-hjkl, resize, session, status/date deltas; retain Quattro terminal features and add descriptions to kept binds | `tmux source-file`; pane/window/session tests; keybinding menu |
| Voxtype configs | Rich custom dictation settings | **ADAPT** | Keep user model/output/VAD/replacement settings; replace SwayOSD glue with native OSD or notifications; keep keyboard suppression only if verified | Record, transcribe, clipboard/paste, DND/indicator, submap reset |
| `starship/`, `yazi/`, `qutebrowser/`, `fcitx5/` | Ordinary app configs | **KEEP** | No Quattro-specific rewrite unless live app versions reject syntax | App-native parse/start tests |
| `nvim`, `nvim-notes`, `nvim-custom` | Three editor profiles | **KEEP + ADAPT INSTALLERS** | Keep profile sources; change theme link to `~/.local/state/omarchy/current/theme/neovim.lua`; verify current `/usr/share/omarchy-nvim/config` contents before copying integration files | Headless startup for all three profiles; theme switch/hotreload |
| `firefox/`, `scripts/install/setup-firefox`, `scripts/link-webapp-firefox`, and callers | Personal profiles, policy, and Firefox web-app command shadow | **DELETE** | Remove the tracked profiles/templates/policy, custom launcher, scripts, setup/relink calls, and profile-specific binding; do not manage Firefox from this repo | No tracked/install-time Firefox profile or policy writes; no packaged command shadow |
| `syncthing.service` | User service override | **DEFER LIVE DECISION** | Compare with the installed package unit; prefer package unit plus a small drop-in over a copied full unit | `systemctl --user cat/status`; sync health |
| `systemd/environment.d/*` | PATH and telemetry | **ADAPT/KEEP** | Keep telemetry; reduce PATH to supported user locations; do not globally expose every stale repo command | `systemctl --user show-environment`; graphical app environment |
| `uwsm/env` | Forces old checkout and PATH | **DELETE** | Let Quattro’s package env bootstrap own `OMARCHY_PATH`; preserve only real user environment through supported env files | `OMARCHY_PATH=/usr/share/omarchy`; correct PATH in session |
| shell aliases/functions/config snippets | Personal shell behavior | **KEEP SELECTIVELY** | Keep user aliases/functions; remove duplicate Omarchy env/bootstrap logic; install only the chosen shell integration | Interactive Bash first; optional shells later |
| `omarchy-choose-shell` | Installs obsolete Omarchy Fish/Zsh packages and setup commands | **DEFER/REWRITE LATER** | Exclude from the initial install; configure alternate shells separately after Quattro is stable | Login shell and desktop environment survive restart |
| generic personal bins | Utility commands | **KEEP WHITELIST** | Publish only audited, non-colliding commands to `~/.local/bin`; do not glob-link every file | `command -v` resolves expected personal and packaged commands |
| `bin/gifrecord` and its binding | GIF wrapper around an obsolete recorder path | **DELETE/USE STOCK** | Remove the command and custom binding; use Quattro’s native `omarchy-capture-screenrecording` menu/commands | Native no-audio, audio, stop, and optional webcam recording paths work |
| `omarchy-audio-input-mute-smart` | Multi-source mic mute with SwayOSD | **ADAPT** | Preserve source-selection logic; replace `omarchy-swayosd-client` with `omarchy osd` | Physical mute key, LED, shell OSD, preferred sources |
| `my-toggle-nightlight` | Manual temperature toggle plus Waybar restart | **DELETE/USE STOCK** | Put desired temperatures in supported Hyprsunset config if needed; use native nightlight service/indicator | Stock key/menu, indicator, temperature |
| six `hyprland-*` action wrapper bins | One-line bridges into `hypr.actions` | **DELETE IF DIRECT BIND HOLDS** | Bind Lua functions directly; keep a wrapper only if an external caller is proven | Action still callable from intended key path |
| `omarchy-ref` | Opens packaged Omarchy source | **KEEP** | `$OMARCHY_PATH` now resolves to `/usr/share/omarchy`; no old-checkout assumption | Opens current packaged source read-only |
| `sync-configs` | Destructive all-in-one relinker | **REPLACE** | Make one explicit, selective fresh-install entrypoint with dry-run and a reversible transaction manifest; no generalized home migration/backup, Waybar, Neowall, UWSM env, full-bin glob, or blind full-Hyprland replacement | Run first in a disposable fresh-Quattro VM; inspect the exact manifest and links |
| `link-configs`, `import-configs`, `omarchy-unlink`, `omarchy-relink` | Legacy update/relink choreography | **DELETE** | Git history is sufficient reference; the fresh-install setup has no unlink/relink lifecycle | No runtime references remain |
| `link-bins` | Glob-links every repo command | **REPLACE** | Use an explicit whitelist and refuse collisions with existing packaged commands | No personal command shadows `/usr/bin/omarchy-*` |
| `dots-setup` | Monolithic package/install/link UI | **REPLACE** | Build one narrow setup entrypoint for a fresh vanilla Quattro home; remove browser setup, NetworkManager migration, old shell packages, Neowall, and stale relinker calls; keep optional provisioning outside the core install | Disposable fresh-Quattro VM test before real use |
| NetworkManager migration scripts | Converts older Omarchy networking | **DELETE** | Fresh Quattro already supplies its supported network stack; no network migration belongs in this repository | Native network panel and NetworkManager remain unchanged |
| `omarchy-theme-sync` integration | Mutates old checkout bin and external theme tool | **DEFER** | Exclude from the initial install; reassess against Quattro hooks/themes later | No core install dependency |
| optional install/security/remote/QEMU scripts | Personal system provisioning | **DEFER** | Not part of the core dotfiles install; audit only before individual use | One script at a time on target |
| archive/WIP content | Historical reference | **LEAVE INERT** | Do not execute or port; cleanup is separate from this install scope | No active caller references it |
| repo docs/decisions | Explain old design | **UPDATE AFTER IMPLEMENTATION** | Record Quattro architecture, retired components, binding decisions, and verification evidence | Docs match implemented tree |

## 5. Binding conflict matrix

### 5.1 Audit result

A static normalization of the pinned Quattro defaults and current `hypr/bindings.lua` found:

- **209 stock binding instances**, including generated workspace bindings;
- **88 directly parseable custom bind/action calls**;
- **46 direct key collisions**;
- additional generated collisions in workspace keys and H/J/K/L loops.

This is a planning map, not the final source of truth. Quattro is alpha; on the target, regenerate the live list with:

```bash
omarchy menu keybindings --print
```

Do this before editing and again after every binding batch.

### 5.2 Binding decisions by group

| Keys | Quattro default | Current override | Planned treatment |
|---|---|---|---|
| `SUPER+1..0`, `SUPER+SHIFT+1..0` | Layout-independent keycode workspace switch/move; also silent-move tier | Rebinds labels and removes keycode variants | **Adopt stock workspace loop** unless a real keyboard-layout problem is demonstrated; keep the useful silent-move tier |
| `SUPER+H/J/K/L` | `J` toggles split; `L` toggles layout; arrows focus | Vim directional focus | **Preserve custom focus**, explicitly document loss/rehome of stock J/L actions |
| `SUPER+SHIFT+H/J/K/L` | No equivalent HJKL set | Vim directional swap | **Preserve** |
| `SUPER+SHIFT+CTRL+H/J/K/L` | No equivalent HJKL set | Directional move | **Preserve** |
| `SUPER+W` | Close window | Close window | **Use stock; delete duplicate** |
| `SUPER+F` family | Fullscreen, tiled fullscreen, full width; `SHIFT+F` file manager | Four explicit fullscreen states | **Preserve custom semantics** with explicit unbinds; file manager remains on custom `SUPER+E` |
| `SUPER+CTRL+H/J/K/L` | Hardware on H; lock on L | Pixel-resize directions | **Preserve custom resize**, but list Hardware/Lock as intentionally displaced; both remain accessible through stock menu/bar |
| `SUPER+BACKSPACE` variants | Transparency, gaps, single-window ratio | Custom gap/border/layout/rounding cycles | **Preserve custom actions** after Lua/API validation; remove Waybar side effects |
| `SUPER+RETURN` | Terminal | Walker launcher | **Preserve launcher intent, replace Walker with native `omarchy-menu toggle apps`** |
| `SUPER+SPACE` | Native menu/launcher route | Old Omarchy menu command | **Use native stock command** |
| brightness/media keys | Native audio/brightness/media commands | Mostly duplicates; custom mic mute | **Use stock defaults**, except explicitly rebind physical mic mute to the adapted smart-mute command |
| `SUPER+CTRL+N` | Native nightlight | Custom nightlight script | **Use stock**; delete custom script/Waybar restart |
| `SUPER+X` | Universal cut | Dismiss one Mako notification | **Use stock universal cut**; use native comma notification bindings |
| `SUPER+SHIFT+X` | X web app when preinstalled binds are enabled | Dismiss all Mako notifications | Disable preinstalled app binds if desired; use native notification command only if the extra key remains valuable |
| `SUPER+CTRL+X` | Voxtype toggle | Mako DND; dictation is on `SUPER+D` | Keep custom dictation key if verified; convert DND to native command or use stock comma DND binding |
| `SUPER+COMMA` | Dismiss one native notification | Signal scratchpad | **Decision gate:** prefer stock notification key; Signal already has a stock/app path and can use another custom key |
| `SUPER+CTRL+A/B/P/T/W` | Audio, Bluetooth, Power, Activity, Network panels | Claude, Qutebrowser, KeePassXC, tmux sessionizer, network scratchpad | Preserve explicit personal app keys where wanted; native panels remain on the default bar/menu; replace the network scratchpad command with native panel IPC if keeping that key |
| `SUPER+G`, `SUPER+ALT+G` | Window group/group-out | terminal scratchpad/GitLab | **Preserve custom**, explicitly drop or rehome group keys |
| `SUPER+O`, `SUPER+P`, `SUPER+T`, `SUPER+SLASH` | Pop, pseudo, float, monitor-scale | Obsidian, btop, terminal, Discord scratchpads | **Preserve custom scratchpad workflow**; user’s alternate monitor scaling remains Shift+Equal/Minus |
| `SUPER+MINUS/EQUAL` modifier family | Three resize magnitudes | utility scratchpad, calendar/email, monitor scaling | **Preserve custom map** after checking every exact modifier; custom HJKL resize covers the stock resize intent |
| `SUPER+SHIFT+A/B/D/M/O/P/W/X` | Stock/preinstalled apps | Personal app/scratchpad choices, including a Firefox `Personal` profile bind | Remove the Firefox profile-specific bind; set `omarchy_preinstalled_bindings = false` only if the remaining custom app set justifies it, then define only the desired personal app bindings |
| Print/capture keys and `SUPER+R` family | Native capture commands/menu | direct grim, removed recorder command, GIF recorder | Use native capture commands; remove the obsolete recorder and `gifrecord` bindings without replacement |
| Voxtype submaps | Native dictation and indicator | keyboard-suppression submap plus old OSD | Preserve suppression only if needed; use current Lua eval and native OSD; remove missing soundboard require |

### 5.3 Binding implementation rules

1. Begin with Quattro’s shipped `hypr/bindings.lua` stub.
2. Set `omarchy_preinstalled_bindings = false` before `require("default.hypr.omarchy")` only if the custom app set is still desired.
3. Do **not** set `omarchy_default_bindings = false`.
4. Use `o.bind(...)` for descriptions and Quattro command conversion.
5. Before replacing any still-active stock key, call `hl.unbind(...)` once using the canonical live spelling.
6. Group changes into four commits/tests:
   1. core WM/navigation;
   2. display/layout actions;
   3. applications/scratchpads;
   4. capture, Voxtype, and submaps.
7. After each group:

```bash
hyprctl reload
hyprctl configerrors
omarchy menu keybindings --print
```

8. Treat any unexpected duplicate or missing description as a failed phase.

## 6. Phased execution plan

### Phase 0 — approval and reference refresh

**Purpose:** ensure this alpha plan still matches upstream on execution day.

1. Review and approve this plan. **Complete 2026-08-02.**
2. Fetch the current Quattro branch and current Quattro installation/configuration documentation. **Complete: no drift; `origin/quattro` remains `12af188304793b65551b5c43d20f02961dc938a9`.**
3. Record any drift from `12af1883` affecting:
   - Hyprland default modules/bindings;
   - shell config/plugin schema;
   - theme state paths;
   - packaged config locations;
   - retained, retired, or renamed commands.
4. Update this plan before implementation if those contracts changed.

**Exit gate:** approved plan and refreshed source anchors. **Passed 2026-08-02.**

### Phase 1 — prepare a fresh-Quattro dotfiles branch off-host

**Purpose:** make the repository safe before touching the Arch machine.

1. Create a dedicated implementation branch in `omarchy-overrides`.
2. Delete the explicitly retired surfaces:
   - `waybar/`;
   - `neowall/`;
   - Neowall bins and installer;
   - custom `bin/omarchy-theme-bg-set`;
   - `firefox/`;
   - `scripts/install/setup-firefox`;
   - `scripts/link-webapp-firefox` and every setup/relink caller;
   - Firefox profile-specific bindings;
   - `bin/gifrecord` and its binding;
   - `uwsm/env`;
   - legacy link/import/unlink/relink scripts;
   - NetworkManager migration scripts and calls;
   - Waybar-specific actions/bindings;
   - custom nightlight wrapper.
3. Rebase terminal and tmux configs from pinned Quattro defaults, applying only documented user deltas.
4. Rebuild `hypr/hyprland.lua` from the Quattro entrypoint and rebase personal modules.
5. Rewrite bindings using the conflict matrix; remove the missing soundboard require.
6. Adapt Voxtype and smart-mic OSD calls to native shell commands.
7. Update Neovim theme paths and installers.
8. Replace config/bin publication with one fresh-install setup entrypoint using explicit source/destination allowlists and a readable `--dry-run`.
9. Give that setup path no legacy-state detection, migration, or reconciliation branches.
10. Do not touch optional system installers unless a retained core config requires them.

**Off-host checks:**

- `bash -n` for maintained Bash scripts;
- JSON/TOML parse checks where possible;
- no active references to Waybar, Walker, Elephant, Mako, SwayOSD, Hyprlock, Hypridle, Swaybg, Neowall, `~/.config/omarchy/current`, or writable `~/.local/share/omarchy/bin`;
- no tracked Firefox profile/policy/template, Firefox setup/link script, profile-specific Firefox binding, `gifrecord` command, or `gifrecord` binding;
- no custom command collides with the current Quattro `/usr/bin/omarchy-*` set;
- every `require("hypr.*")` resolves to a tracked module;
- the setup dry-run contains only the reviewed fresh-Quattro allowlist;
- repository remains clean after checks.

**Exit gate:** reviewable branch with passing static checks and no target-machine action.

### Phase 2 — disposable fresh-Quattro installation rehearsal

**Purpose:** prove the setup path repeatedly against the only supported starting state before using it on the target machine.

Use `dev3` as the preferred rehearsal host. Reach it with the user SSH configuration because this workstation’s system SSH drop-in is broken:

```bash
ssh -F ~/.ssh/config dev3
```

All Incus mutations below require a separate implementation approval. Use a dedicated project or, if project isolation proves impractical, an unambiguous `omarchy-q4-*` prefix in the existing project. Never delete or modify the existing `nix-vm` or `pas-micro-os-golden` instances.

#### 2.1 Capacity and console gates

1. Re-run `incus storage info default`, `incus list --all-projects`, host memory/CPU checks, and the ISO HTTP metadata check.
2. Approve a guest disk size only after checking the Quattro installer requirement and physical Btrfs headroom. Treat the guest disk as sparse allocation, not free capacity.
3. Download the exact pinned Quattro ISO once, calculate and record its SHA-256, byte size, `Last-Modified`, and URL. No published checksum was found beside the alpha4 ISO, so record that provenance limitation explicitly.
4. Import it as an ISO custom volume, then remove the staging download after the imported volume is verified to avoid retaining two 6.06 GiB copies.
5. Before installing, prove either:
   - the installer is usable on `incus console <vm>` over serial; or
   - an approved operator can reach `incus console <vm> --type=vga` through SPICE.
6. If neither console route works, stop. Do not enable an Incus network listener, open firewall ports, or add remote trust without a separate security review and explicit approval.

#### 2.2 Create the vanilla Quattro baseline

Follow the official Incus ISO-VM pattern, using reviewed CPU/RAM/disk values:

```bash
incus init omarchy-q4-alpha4 --empty --vm \
  -c security.secureboot=false \
  -c limits.cpu=<approved-cpus> \
  -c limits.memory=<approved-memory> \
  -d root,size=<approved-disk-size>

incus storage volume import default <downloaded-iso> \
  omarchy-quattro-alpha4-iso --type=iso

incus config device add omarchy-q4-alpha4 install-media disk \
  pool=default source=omarchy-quattro-alpha4-iso boot.priority=10
```

1. Boot the official Quattro ISO and perform its normal whole-disk installation; do not bootstrap from `images:archlinux`, `omarchy.org/install`, or hand-installed Quattro packages.
2. Detach `install-media` after installation so the VM boots from its virtual disk.
3. Complete the first login/finalization exactly as a new user would.
4. Confirm the unmodified shell, launcher, notifications, OSD, lock/idle, theme/background switching, screenshot, and native screen recording work as far as the virtual display supports.
5. Record package versions, `/usr/share/omarchy/version`, the installed Omarchy source/package revision, Hyprland version, stock config hashes, and `hyprctl configerrors`.
6. Shut the VM down cleanly and create a **stateless, stopped-instance** snapshot:

```bash
incus stop omarchy-q4-alpha4
incus snapshot create omarchy-q4-alpha4 vanilla-quattro-alpha4
```

Do not install the dotfiles, clone their repository, or add test tooling before this snapshot.

#### 2.3 Automation access without corrupting the baseline

1. Preserve `vanilla-quattro-alpha4` as the exact post-install snapshot.
2. First check whether the stock guest already permits SSH-based test execution.
3. If it does not, restore the vanilla snapshot, add the Incus agent from `agent:config`, install it in the guest, and create a second clearly named `harness-ready-alpha4` snapshot.
4. Record the Incus agent and any test-only SSH configuration as the complete delta between the two snapshots. Never call `harness-ready-alpha4` “vanilla.”
5. Prefer host-side collection of manifests, hashes, logs, screenshots, and test results; copy evidence out before every restore.

#### 2.4 Repeatable test loop

For every clean install attempt:

```bash
incus stop omarchy-q4-alpha4
incus snapshot restore omarchy-q4-alpha4 harness-ready-alpha4
incus start omarchy-q4-alpha4
```

Use `vanilla-quattro-alpha4` instead when the test does not require agent/SSH automation.

1. Confirm the selected snapshot identity and wait for the guest/session to become healthy.
2. Transfer or clone the exact implementation commit under test.
3. Run the setup entrypoint with `--dry-run`.
4. Review the full write/link manifest; reject any path outside the explicit user-owned allowlist.
5. Run the setup entrypoint once and capture its transaction manifest.
6. Reboot or log out/in, then run all static and live checks from Phases 4–6 plus the final acceptance criteria.
7. Confirm `/usr/share/omarchy` is unchanged, packaged commands are not shadowed, and the stock Quickshell/bar remains active.
8. Copy all evidence out of the guest, stop it, restore the same baseline snapshot, and repeat the install.
9. Compare both runs’ allowlisted destination manifests and normalized results; they must match.

Use stopped-instance snapshots rather than stateful RAM snapshots. Do not snapshot a running Hyprland/Quickshell session and treat that as a clean boot baseline.

When a rehearsal exposes a non-vanilla assumption, fix the dotfiles against the current vanilla Quattro base rather than adding historical-state discovery or generalized `$HOME` reconciliation.

**Exit gate:** two successful installs from the same pinned snapshot with identical allowlisted results, retained test evidence, no host-capacity warning, and a separately documented physical-hardware test list.

#### 2.5 Execution result — complete 2026-08-03

- Installed the official `omarchy-quattro-alpha4.iso` into Incus VM `omarchy-quattro-alpha4-test` on `dev3`: 4 vCPU, 8 GiB RAM, 40 GiB Btrfs-backed disk, Secure Boot disabled.
- Verified Omarchy `4.0.0.alpha` (`omarchy-dev` `4.0.0.r1458.gfa6b5fc-1`), Hyprland `0.56.1`, stock Quickshell, Limine/UKI disk boot, first-user finalization, and empty stock `hyprctl configerrors`.
- Preserved stopped-instance snapshots `installed-pristine`, `harness-ready`, and `candidate-validated`. The final instance is stopped at `candidate-validated`; only its root disk is attached. ISO/CIDATA devices and `raw.qemu` optical boot were removed.
- The final candidate is commit `fab62f7f571b4567c7df40b119b7cde051d8117b`. Its Git archive is 2,068,480 bytes with SHA-256 `394722f08f97b4a3e798c39656c92abc27dda76f39d080213f8164df18f4c7b8`.
- Final explicit six-group dry run produced 93 destination actions: 89 links, three copied Neovim trees, and one managed shell block. It created no state, install tree, or manifest.
- Final install transaction recorded 112 manifest entries: 87 links, 21 directories, three trees, and one managed file. `/usr/share/omarchy` remained byte-for-byte stable at normalized tree SHA-256 `9074fd9e6a150e4bbf09239faa08f577854c4a572e8162e3af4fea18cc45b137`.
- VM testing found and fixed one real Quattro issue: the custom Neovim profile called removed Blink Task method `pwait()`. Commit `fab62f7` removes the obsolete callback and delegates release-binary handling to Blink. A clean-cache Lazy sync then passed.
- Final live checks passed: one Hyprland process, one stock Quickshell process, empty config errors, zero failed user units, native Omarchy keybinding-menu visibility, all eight helper commands, tmux config, 53 unbroken background links, and a real `foot` window launched through `xdg-terminal-exec`.
- All three Neovim profiles completed clean headless Lazy sync/startup checks. The custom profile logged only the expected Java language-server skip because the rehearsal VM lacks `jlink`.
- Explicit rollback returned status `rolled-back`, restored vanilla Hyprland/Alacritty and stock bindings, removed all recorded helper/background/config links, left Quickshell healthy, and preserved the package-tree hash. The validated candidate snapshot was restored afterward.
- Retained host-side evidence is under `/home/pastk/workspace/.hermes/quattro-evidence/`, including the final dry run, install log, manifest, runtime checks, three Neovim logs, and rollback verification.
- Publication status: the LLM Wiki record is pushed. Repository `origin` now uses `ssh://git@ssh.code.lel.myparse.win:22022/r3b1s/omarchy-overrides.git`; `main` at `cc40c9604210fad32b6df2bce676bbba93029466` and `feat/quattro-native` at `fab62f7f571b4567c7df40b119b7cde051d8117b` are published and tracking their remote branches.
- VM-only limitations remain for physical hardware: monitor topology/scaling, audio/microphone behavior, lock/idle, theme propagation across real applications, screenshot/screen recording, GPU behavior, and optional app binaries not installed in this minimal guest (`ghostty`, `qutebrowser`, and `yazi`). Their retained configs passed static parsing where applicable.

### Phase 3 — target vanilla Quattro baseline

**Purpose:** confirm the declared stock assumptions immediately before the first supported install.

Proceed only after the user confirms the target is a fresh vanilla Quattro installation. Verify the short stock baseline that the overrides depend on:

- `OMARCHY_PATH=/usr/share/omarchy` and packaged commands resolve under `/usr/bin`;
- Hyprland loads the stock Lua config with no errors;
- Quickshell, the default bar, launcher, and root menu work;
- native theme/background switching and native screen recording work;
- the new setup entrypoint’s `--dry-run` matches the reviewed allowlist from Phase 2.

Do not inventory an old checkout, inspect browser profiles, create a whole-home backup, or run a relink script. If this baseline is not vanilla Quattro, stop and reprovision rather than add another supported state.

**Exit gate:** user-confirmed fresh Quattro baseline and an unchanged reviewed dry-run manifest.

### Phase 4 — low-risk personal configs

Apply and verify one group at a time:

1. shell aliases/functions and telemetry;
2. Starship, Yazi, qutebrowser, fcitx5;
3. Alacritty and Ghostty rebased configs;
4. tmux rebased config;
5. Neovim profiles and theme integration;
6. custom static backgrounds through the native Omarchy path.

Do not apply Hyprland bindings in this phase.

**Exit gate:** each application starts, parses its config, and survives theme changes.

### Phase 5 — Hyprland non-binding modules

Apply in this order, validating after every file:

1. `hyprland.lua` entrypoint;
2. monitors;
3. input;
4. look-and-feel;
5. layouts and retained layout scripts;
6. window rules;
7. minimal autostart additions;
8. compositor action module without Waybar code.

For every step:

```bash
hyprctl reload
hyprctl configerrors
```

Also perform the behavior-specific visual/live check. If one module fails, restore that one stock file/module and continue only after root cause is understood.

**Exit gate:** clean reload twice, expected visual/layout/window behavior, no duplicate shell or daemon.

### Phase 6 — bindings in audited batches

1. Capture the live stock list.
2. Apply core WM/navigation bindings.
3. Validate and compare.
4. Apply display/layout actions.
5. Validate and compare.
6. Apply applications/scratchpads with `omarchy_preinstalled_bindings = false` if approved.
7. Validate and compare.
8. Apply Voxtype/submaps last; leave Quattro capture bindings native and do not add `gifrecord`.
9. Validate every physical multimedia key and every deliberately displaced stock feature.

**Exit gate:** no duplicate bindings, no silent loss of critical lock/capture/input behavior, and all descriptions appear in the keybinding viewer.

### Phase 7 — deferred integrations

Only after the desktop is stable:

- smart multi-source microphone mute;
- Voxtype keyboard suppression if still needed;
- Syncthing package unit/drop-in decision;
- alternate shells;
- optional QEMU, remote, security, package, and repository installers;
- theme-sync reassessment.

Soundboard integration remains disabled until its missing source/assets are deliberately restored.

### Phase 8 — cleanup and documentation

1. Remove stale docs/comments that describe retired components or upgrade/relink workflows.
2. Update repository decisions and README with the fresh-Quattro-only install contract.
3. Run the complete static and live verification set.
4. Commit in small area-based commits, then push.
5. After user approval, write the durable LLM Wiki installation page with:
   - provenance commits;
   - final retain/adapt/delete decisions;
   - the fresh-vanilla-Quattro prerequisite;
   - binding conflict decisions;
   - test evidence;
   - remaining deferred items;
   - links to relevant Omarchy/Hyprland documentation.

## 7. Rollback strategy

Rollback covers only changes made by this fresh-install setup; it is not an operating-system or historical-home rollback system:

1. **Transaction record:** before changing an allowlisted vanilla user file, save that exact file in a run-specific transaction directory and record every created link/file in a machine-readable manifest. Do not scan or archive unrelated home content.
2. **Per-file:** remove the recorded personal link/file and restore its transaction copy, or remove the last personal Lua module require when the stock entrypoint itself was not replaced.
3. **Per-phase:** uninstall only the paths listed for the failed phase, restore their transaction copies, and reset the implementation branch to the previous verified commit.
4. **Desktop rescue:** from TTY, restore the transaction copy of the vanilla `~/.config/hypr/hyprland.lua` and affected shipped user modules, then reboot/reload.
5. **Whole install:** replay the transaction manifest in reverse. If the original vanilla state cannot be proven after that, reprovision the fresh Quattro user/system instead of guessing.
6. Never modify or treat `/usr/share/omarchy` as rollback data; it remains package-owned throughout.

## 8. Final acceptance criteria

Installation is complete only when all of the following are true:

- stock Quattro shell/bar is still the active bar with no custom replacement;
- no Neowall or Waybar files, commands, units, processes, or active references remain;
- no custom Firefox profile, template, policy, setup/link script, profile-specific binding, or packaged-command shadow remains;
- `gifrecord` and its binding are absent, while native Quattro screen recording works;
- `/usr/share/omarchy` is untouched and package-owned;
- `OMARCHY_PATH` and command resolution follow Quattro’s package model;
- Hyprland reloads twice with empty config errors;
- every retained custom binding is documented against the displaced Quattro default;
- default menu/bar paths still expose any stock feature removed from a personal hotkey;
- terminal Shift/Alt-Shift Return and tmux extended keys work;
- theme changes update terminals, tmux, Neovim, lock screen, and background state;
- Voxtype and smart mic mute use native Quattro feedback paths;
- all three Neovim profiles start cleanly;
- config publication is allowlisted and cannot shadow packaged Omarchy commands accidentally;
- the setup path contains no Omarchy 3.8.x or arbitrary-home migration branches;
- optional installers remain outside the core install path;
- the transaction manifest and touched-file copies remain available until the user explicitly closes the install.

## 9. Source references

Primary local evidence:

- `/home/pastk/upstream/omarchy/AGENTS.md`
- `/home/pastk/upstream/omarchy/docs/file-layout.md`
- `/home/pastk/upstream/omarchy/docs/omarchy-shell.md`
- `/home/pastk/upstream/omarchy/docs/theming.md`
- `/home/pastk/upstream/omarchy/bin/omarchy-capture-screenrecording`
- `/home/pastk/upstream/omarchy/bin/omarchy-capture-screenrecording-with-webcam`
- `/home/pastk/upstream/omarchy/config/hypr/`
- `/home/pastk/upstream/omarchy/default/hypr/`
- `/home/pastk/upstream/omarchy/config/omarchy/shell.json`
- `/home/pastk/upstream/omarchy/default/omarchy/omarchy-menu.jsonc`
- `/home/pastk/upstream/omarchy/shell/plugins/`
- `/home/pastk/repowise-workspace/repos/omarchy-overrides/`

Official upstream discussion/reference:

- <https://github.com/basecamp/omarchy/pull/6231>
- <https://github.com/basecamp/omarchy/tree/quattro>

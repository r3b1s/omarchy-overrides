# Omarchy Overrides

Personal user-owned overrides for a **fresh vanilla Omarchy Quattro 4.0 alpha** installation.

This branch does not support upgrading an older Omarchy home. It keeps Quattro's package-owned defaults under `/usr/share/omarchy`, loads stock Hyprland/Quickshell behavior first, and installs only explicit user overrides.

## Supported setup

Preview the complete installation without changing files:

```bash
./bin/dots-setup --fresh-quattro --dry-run
```

Install every supported group:

```bash
./bin/dots-setup --fresh-quattro
```

Install selected groups by repeating `--group`:

```bash
./bin/dots-setup --fresh-quattro --group terminal --group hypr
```

Available groups:

- `terminal` — Alacritty, Ghostty, tmux, Starship, and `tmux-sessionizer`
- `hypr` — personal Hyprland Lua modules/scripts and their required helper binaries
- `voxtype` — personal Voxtype config with Quattro-native OSD integration
- `apps` — qutebrowser and Yazi configs
- `shell` — a managed Bash/Zsh source block for aliases, env, and functions
- `backgrounds` — theme-scoped files under `~/.config/omarchy/backgrounds/<theme>/`
- `nvim` — package-backed main, notes, and standalone custom profiles
- `core` — terminal, Hyprland, apps, shell, backgrounds, and Neovim; this is the default when no group is specified

Voxtype is excluded from `core` because it is an optional Quattro package. Select
`--group voxtype` after installing Voxtype through Omarchy; setup fails closed if
the command is unavailable.

The setup command:

- refuses to run without explicit fresh-Quattro confirmation;
- verifies the Quattro version/layout before changing files;
- never writes to `/usr/share/omarchy`;
- never installs packages or enables services;
- rejects local-bin names that collide with packaged Omarchy commands;
- backs up every replaced target into a transaction directory;
- prints the manifest and exact rollback command after success.

Rollback example:

```bash
~/.local/share/omarchy-overrides/bin/dots-setup \
  --rollback ~/.local/state/omarchy-overrides/transactions/<transaction>/manifest.tsv
```

## Neovim profiles

- `nvim` — main profile layered over `/usr/share/omarchy-nvim/config`
- `nvim-notes` — notes-focused profile layered over the same packaged base; run with `NVIM_APPNAME=nvim-notes nvim` or the `notes` alias
- `nvim-custom` — standalone profile for the `vim` alias using `lazy.nvim`

The `nvim` setup group builds all three profiles transactionally and links the active theme from `~/.local/state/omarchy/current/theme/neovim.lua`.

Each profile directory has its own `README.md` and `AGENTS.md`.

## Intentionally retired

The supported setup path does not contain Waybar, Neowall, Firefox profile/policy management, GIF recording, NetworkManager migration scripts, UWSM env-file management, packaged-command shadows, or broad bin/config relinkers.

Optional package/service provisioning scripts that remain under `scripts/` are not called by `dots-setup` and must be reviewed separately before use.

## Tests

```bash
./test/setup-quattro-test.sh
```

The test exercises confirmation and collision guards, dry-run immutability, a complete fake-home install, transaction manifest creation, and rollback restoration.

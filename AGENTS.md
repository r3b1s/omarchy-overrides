# AGENTS

Read this file before making broad repo changes.

## Repo purpose

This repository contains personal Omarchy override files, helper scripts, and editor/system configuration used on a real machine. It is not a polished product repo; it is an actively used customization repo with some areas that have drifted over time.

## Supported state

`bin/dots-setup` is the only supported setup path. It targets a fresh vanilla
Omarchy Quattro 4.0 alpha installation, requires `--fresh-quattro`, uses an
explicit user-path allowlist, and records a rollback manifest.

Other scripts under `scripts/` are optional/manual surfaces and are not called
by the supported setup path. Do not assume they are current merely because they
remain in the repository.

## Neovim configs

This repo currently has three Neovim config directories:
- `nvim` - main profile layered on Quattro's package-backed Neovim config
- `nvim-notes` - notes profile layered on the same package-backed config
- `nvim-custom` - standalone profile for the `vim` alias using `lazy.nvim`

All three are built transactionally by the `nvim` group in `bin/dots-setup`.

Each of those directories contains its own `README.md` and `AGENTS.md`. Read the local `README.md` before editing that config.

## Omarchy / system config safety

This repo is for user overrides. When dealing with Omarchy-installed systems:
- exercise caution when this repo is *currently-installed & effective* on a real Omarchy distribution
- prefer editing user override locations and repo-managed files
- do not assume upstream Omarchy internals are stable across updates
- verify current behavior before changing install/setup logic
- avoid broad refactors unless the user explicitly asks for them
- be aware that this repo is intended to be installed in the user-specific `~/.local/share/omarchy-overrides/`.
  - this matches the official Omarchy repo's pattern -> the official Omarchy repo, also used for system configuration, is located at `~/.local/share/omarchy/`

## Working style

- Be conservative.
- Preserve user intent over architectural cleanup.
- Call out stale or uncertain areas plainly.
- Unless explicitly requested, do not try to repair all broken legacy setup flows in one pass.

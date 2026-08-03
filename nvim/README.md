# nvim

Base Neovim override set for the default `nvim` profile.

## Purpose
- Layers custom overrides on top of the LazyVim starter.
- Keeps Omarchy theme integration from the install script.
- Acts as the main day-to-day config launched with `nvim`.

## Layout
- `lua/config/keymaps.lua` - custom keymaps.
- `lua/config/options.lua` - custom editor options.
- `lua/plugins/` - plugin override files for completion, LSP, Mason, Ansible, bullets, Harpoon, Yazi, Oil, and UI overrides.

## Install / run
- Install with: `bin/dots-setup --fresh-quattro --group nvim`
- Run with: `nvim`

## Notes
- This directory is not a full standalone config by itself.
- Setup copies Quattro's package-backed `/usr/share/omarchy-nvim/config` into a staged profile, overlays these files, and swaps the result into place transactionally.
- The active theme is linked from `~/.local/state/omarchy/current/theme/neovim.lua`.

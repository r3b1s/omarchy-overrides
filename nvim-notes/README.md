# nvim-notes

Notes-focused Neovim override set for the `nvim-notes` profile.

## Purpose
- Layers custom overrides on top of the LazyVim starter.
- Adds markdown and note-taking behavior for the notes workflow.
- Intended to be launched with `NVIM_APPNAME=nvim-notes nvim` or the `notes` alias.

## Layout
- `lua/config/keymaps.lua` - custom keymaps.
- `lua/config/options.lua` - custom editor options.
- `lua/plugins/notes.lua` - Obsidian and markdown rendering plugins.
- `lua/plugins/` - other plugin override files shared with the base profile.

## Install / run
- Install with: `bin/dots-setup --fresh-quattro --group nvim`
- Run with: `notes`

## Notes
- This directory is not a full standalone config by itself.
- Setup copies Quattro's package-backed `/usr/share/omarchy-nvim/config` into a staged profile, overlays these files, and swaps the result into place transactionally.
- The active theme is linked from `~/.local/state/omarchy/current/theme/neovim.lua`.

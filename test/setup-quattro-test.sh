#!/bin/bash

set -euo pipefail

ROOT="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"
SETUP="$ROOT/bin/dots-setup"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

HOME_DIR="$TMP/home"
OMARCHY="$TMP/omarchy"
NVIM_PACKAGE="$TMP/omarchy-nvim/config"
mkdir -p \
  "$TMP/bin" \
  "$HOME_DIR/.config/hypr" \
  "$HOME_DIR/.config/alacritty" \
  "$OMARCHY/default/hypr" \
  "$OMARCHY/bin" \
  "$NVIM_PACKAGE/lua/plugins" \
  "$NVIM_PACKAGE/plugin/after"

printf '%s\n' '4.0.0.alpha' >"$OMARCHY/version"
printf '%s\n' '-- fake bootstrap' >"$OMARCHY/default/hypr/bootstrap.lua"
printf '%s\n' '-- fake defaults' >"$OMARCHY/default/hypr/omarchy.lua"
printf '%s\n' '-- vanilla hyprland' >"$HOME_DIR/.config/hypr/hyprland.lua"
printf '%s\n' 'vanilla-alacritty' >"$HOME_DIR/.config/alacritty/alacritty.toml"
printf '%s\n' '# vanilla bashrc' >"$HOME_DIR/.bashrc"
printf '%s\n' '-- package init' >"$NVIM_PACKAGE/init.lua"
printf '%s\n' 'return {}' >"$NVIM_PACKAGE/lua/plugins/all-themes.lua"
printf '%s\n' 'return {}' >"$NVIM_PACKAGE/lua/plugins/omarchy-theme-hotreload.lua"
printf '%s\n' '-- transparency' >"$NVIM_PACKAGE/plugin/after/transparency.lua"
mkdir -p "$HOME_DIR/.local/state/omarchy/current/theme"
printf '%s\n' 'return {}' >"$HOME_DIR/.local/state/omarchy/current/theme/neovim.lua"
printf '%s\n' '#!/bin/bash' 'exit 0' >"$TMP/bin/voxtype"
chmod 755 "$TMP/bin/voxtype"

run_setup() {
  env \
    HOME="$HOME_DIR" \
    PATH="$TMP/bin:/usr/bin:/bin" \
    OMARCHY_OVERRIDES_HOME="$HOME_DIR" \
    OMARCHY_PATH="$OMARCHY" \
    OMARCHY_NVIM_CONFIG="$NVIM_PACKAGE" \
    "$SETUP" "$@"
}

if run_setup --dry-run --group terminal >/dev/null 2>&1; then
  echo 'FAIL: install did not require --fresh-quattro' >&2
  exit 1
fi

rm "$TMP/bin/voxtype"
if run_setup --fresh-quattro --dry-run --group voxtype >/dev/null 2>&1; then
  echo 'FAIL: optional Voxtype dependency was not enforced' >&2
  exit 1
fi
printf '%s\n' '#!/bin/bash' 'exit 0' >"$TMP/bin/voxtype"
chmod 755 "$TMP/bin/voxtype"

touch "$OMARCHY/bin/hyprland-monitor-scale"
if run_setup --fresh-quattro --dry-run --group hypr >/dev/null 2>&1; then
  echo 'FAIL: packaged command collision was not rejected' >&2
  exit 1
fi
rm "$OMARCHY/bin/hyprland-monitor-scale"

dry_output="$(run_setup --fresh-quattro --dry-run)"
grep -F 'DRY-RUN LINK' <<<"$dry_output" >/dev/null
grep -F 'DRY-RUN TREE package-backed-nvim' <<<"$dry_output" >/dev/null
grep -F 'no files changed and no manifest created' <<<"$dry_output" >/dev/null
if grep -F '/voxtype/config.toml' <<<"$dry_output" >/dev/null; then
  echo 'FAIL: optional Voxtype group was included in core' >&2
  exit 1
fi
[[ ! -e $HOME_DIR/.local/share/omarchy-overrides ]]
[[ ! -e $HOME_DIR/.local/state/omarchy-overrides ]]
[[ $(<"$HOME_DIR/.config/alacritty/alacritty.toml") == 'vanilla-alacritty' ]]

# Fail after terminal links have been created and prove the ERR trap restores
# every earlier mutation automatically.
printf '%s\n' '# >>> omarchy-overrides >>>' >"$HOME_DIR/.bashrc"
if run_setup --fresh-quattro --group terminal --group shell >/dev/null 2>&1; then
  echo 'FAIL: malformed managed block did not stop installation' >&2
  exit 1
fi
[[ ! -e $HOME_DIR/.local/share/omarchy-overrides ]]
[[ $(<"$HOME_DIR/.config/alacritty/alacritty.toml") == 'vanilla-alacritty' ]]
[[ $(<"$HOME_DIR/.bashrc") == '# >>> omarchy-overrides >>>' ]]
printf '%s\n' '# vanilla bashrc' >"$HOME_DIR/.bashrc"

install_output="$(run_setup --fresh-quattro --group core --group voxtype)"
manifest=""
while IFS= read -r line; do
  [[ $line == 'Manifest: '* ]] && manifest="${line#Manifest: }"
done <<<"$install_output"

[[ -n $manifest && -f $manifest ]]
[[ $(<"$(dirname "$manifest")/status") == 'applied' ]]
[[ -L $HOME_DIR/.local/share/omarchy-overrides ]]
[[ $(readlink -f "$HOME_DIR/.local/share/omarchy-overrides") == "$ROOT" ]]
[[ -L $HOME_DIR/.config/alacritty/alacritty.toml ]]
[[ $(readlink -f "$HOME_DIR/.config/alacritty/alacritty.toml") == "$ROOT/alacritty/alacritty.toml" ]]
[[ -L $HOME_DIR/.config/hypr/hyprland.lua ]]
[[ -L $HOME_DIR/.local/bin/hyprland-monitor-scale ]]
[[ -x $HOME_DIR/.config/hypr/scripts/delta-resize ]]
for key in H J K L; do
  grep -F "exec(\"SUPER + CTRL + $key\"" "$HOME_DIR/.config/hypr/bindings.lua" |
    grep -F '{ repeating = true }' >/dev/null
done
if grep -Eq '(^|[[:space:]])bc([[:space:]]|$)' "$HOME_DIR/.config/hypr/scripts/delta-resize"; then
  echo 'FAIL: delta-resize depends on bc, which is not part of vanilla Quattro' >&2
  exit 1
fi
[[ -L $HOME_DIR/.config/voxtype/config.toml ]]
[[ -L $HOME_DIR/.config/qutebrowser/config.py ]]
[[ -L $HOME_DIR/.config/omarchy/backgrounds/tokyo-night/00-tokyo-night.png ]]
grep -F '# >>> omarchy-overrides >>>' "$HOME_DIR/.bashrc" >/dev/null
[[ -f $HOME_DIR/.config/nvim/init.lua ]]
[[ -f $HOME_DIR/.config/nvim/lua/plugins/ansible.lua ]]
[[ -L $HOME_DIR/.config/nvim/lua/plugins/theme.lua ]]
[[ -f $HOME_DIR/.config/nvim-notes/lua/plugins/notes.lua ]]
[[ -f $HOME_DIR/.config/nvim-custom/init.lua ]]
[[ -f $HOME_DIR/.config/nvim-custom/lua/plugins/omarchy_theme.lua ]]

run_setup --rollback "$manifest" >/dev/null
[[ $(<"$(dirname "$manifest")/status") == 'rolled-back' ]]
[[ ! -e $HOME_DIR/.local/share/omarchy-overrides ]]
[[ ! -e $HOME_DIR/.local/bin/hyprland-monitor-scale ]]
[[ ! -e $HOME_DIR/.config/nvim-notes ]]
[[ ! -e $HOME_DIR/.config/nvim-custom ]]
[[ $(<"$HOME_DIR/.config/alacritty/alacritty.toml") == 'vanilla-alacritty' ]]
[[ $(<"$HOME_DIR/.config/hypr/hyprland.lua") == '-- vanilla hyprland' ]]
[[ $(<"$HOME_DIR/.bashrc") == '# vanilla bashrc' ]]

echo 'PASS: fresh-Quattro guards, dry-run, automatic rollback, install, manifest, and explicit rollback'

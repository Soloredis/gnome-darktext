#!/usr/bin/env bash
# Removes Twilight-Yaru and restores the settings from before install.sh or full.sh ran.
#
# Options:
#   --remove-extensions   Also delete the extensions this setup uses
set -euo pipefail

# Everything runs inside main, so a download that gets cut off does nothing.
main() {

remove=no
for arg in "$@"; do
  case "$arg" in
    --remove-extensions) remove=yes ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

# Extensions this setup uses. Only ones in your home folder can be removed.
remove_extensions() {
  local uuid dir
  echo "Removing extensions:"
  for uuid in \
    blur-my-shell@aunetx \
    simple-taskbar@sultech \
    just-perfection-desktop@just-perfection \
    gnome-mosaic@jardon.github.com \
    rounded-window-corners@ztrahmet.github.io \
    workspace-indicator@gnome-shell-extensions.gcampax.github.com \
    appindicatorsupport@rgcjonas.gmail.com \
    caffeine@patapon.info \
    user-theme@gnome-shell-extensions.gcampax.github.com \
    simple-weather@romanlefler.com; do
    dir="$HOME/.local/share/gnome-shell/extensions/$uuid"
    if [ -d "$dir" ]; then
      gnome-extensions uninstall "$uuid" 2>/dev/null || rm -rf "$dir"
      echo "  removed    $uuid"
    elif [ -d "/usr/share/gnome-shell/extensions/$uuid" ]; then
      echo "  left       $uuid (installed by your system)"
    fi
  done
}

STATE_DIR="$HOME/.local/share/gnome-darktext"
BACKUP="$STATE_DIR/previous-settings"
GTK_CSS="$HOME/.config/gtk-4.0/gtk.css"
GTK_BEGIN="/* gnome-darktext: begin */"
GTK_END="/* gnome-darktext: end */"

# Take this theme's block out of gtk.css, leaving anything else in it alone.
remove_app_tweaks() {
  if [ -f "$GTK_CSS" ] && grep -qF "$GTK_BEGIN" "$GTK_CSS" && grep -qF "$GTK_END" "$GTK_CSS"; then
    sed -i --follow-symlinks '\|gnome-darktext: begin|,\|gnome-darktext: end|d' "$GTK_CSS"
  fi
}

MODE_CHANGE=/org/gnome/shell/extensions/simple-taskbar/panel-profile-transition
OLD_TWEAKS="$STATE_DIR/previous-app-tweaks.css"

if [ -f "$BACKUP" ]; then
  # Stops Simple Desktop swapping its own saved settings in halfway through.
  dconf write "$MODE_CHANGE" true
  while read -r key value; do
    [ -n "$key" ] || continue
    if [ "$value" = reset ]; then
      dconf reset "$key"
    else
      dconf write "$key" "$value"
    fi
  done <"$BACKUP"
  dconf reset "$MODE_CHANGE"
  rm "$BACKUP"
else
  echo "No saved settings found, so only the theme will be removed."
  dconf reset /org/gnome/shell/extensions/user-theme/name
fi

# The last two are names this theme used before.
for name in Twilight-Yaru LightBlur-Yaru DarkText; do
  rm -f "$HOME/.themes/$name/gnome-shell/gnome-shell.css"
  rmdir "$HOME/.themes/$name/gnome-shell" "$HOME/.themes/$name" 2>/dev/null || true
done

remove_app_tweaks
if [ -f "$OLD_TWEAKS" ]; then
  mkdir -p "$(dirname "$GTK_CSS")"
  cat "$OLD_TWEAKS" >>"$GTK_CSS"
  rm "$OLD_TWEAKS"
fi
rmdir "$STATE_DIR" 2>/dev/null || true
if [ -f "$GTK_CSS" ] && [ ! -L "$GTK_CSS" ] && [ ! -s "$GTK_CSS" ]; then
  rm "$GTK_CSS"
fi

if [ "$remove" = yes ]; then
  remove_extensions
else
  echo "Your extensions are still installed. To delete them too, use --remove-extensions."
fi
echo "Twilight-Yaru is removed. Log out and back in to finish."
}

main "$@"

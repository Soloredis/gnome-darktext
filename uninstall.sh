#!/usr/bin/env bash
# Removes the DarkText theme and restores the settings from before install.sh or full.sh ran.
set -euo pipefail

THEME_DIR="$HOME/.themes/LightBlur-Yaru"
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

if [ -f "$BACKUP" ]; then
  while read -r key value; do
    [ -n "$key" ] || continue
    if [ "$value" = reset ]; then
      dconf reset "$key"
    else
      dconf write "$key" "$value"
    fi
  done <"$BACKUP"
  rm "$BACKUP"
  rmdir "$STATE_DIR" 2>/dev/null || true
else
  echo "No saved settings found, so only the theme will be removed."
  dconf reset /org/gnome/shell/extensions/user-theme/name
fi

rm -f "$THEME_DIR/gnome-shell/gnome-shell.css"
rmdir "$THEME_DIR/gnome-shell" "$THEME_DIR" 2>/dev/null || true

remove_app_tweaks
if [ -f "$GTK_CSS" ] && [ ! -L "$GTK_CSS" ] && [ ! -s "$GTK_CSS" ]; then
  rm "$GTK_CSS"
fi

echo "DarkText is removed. Log out and back in to finish."
echo "Your extensions are still installed."

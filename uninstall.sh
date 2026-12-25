#!/usr/bin/env bash
# Removes the DarkText theme and restores the settings from before install.sh or full.sh ran.
set -euo pipefail

THEME_DIR="$HOME/.themes/LightBlur-Yaru"
STATE_DIR="$HOME/.local/share/gnome-darktext"
BACKUP="$STATE_DIR/previous-settings"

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

echo "DarkText is removed. Log out and back in to finish."
echo "Your extensions are still installed."

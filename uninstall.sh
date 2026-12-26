#!/usr/bin/env bash
# Removes Twilight-Yaru and restores the settings from before install.sh or full.sh ran.
set -euo pipefail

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

# The last two are names this theme used before.
for name in Twilight-Yaru LightBlur-Yaru DarkText; do
  rm -f "$HOME/.themes/$name/gnome-shell/gnome-shell.css"
  rmdir "$HOME/.themes/$name/gnome-shell" "$HOME/.themes/$name" 2>/dev/null || true
done

remove_app_tweaks
if [ -f "$GTK_CSS" ] && [ ! -L "$GTK_CSS" ] && [ ! -s "$GTK_CSS" ]; then
  rm "$GTK_CSS"
fi

echo "Twilight-Yaru is removed. Log out and back in to finish."
echo "Your extensions are still installed."

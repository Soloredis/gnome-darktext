#!/usr/bin/env bash
# Installs the DarkText theme and the extension settings it needs.
# Works from a copy of the repo (./install.sh) or straight from the web (curl ... | bash).
# Safe to run again after an update. Undo everything with uninstall.sh
set -euo pipefail

REPO_URL="${DARKTEXT_URL:-https://raw.githubusercontent.com/Soloredis/gnome-darktext/main}"
CSS=theme/DarkText/gnome-shell/gnome-shell.css

# Everything runs inside main, so a download that gets cut off does nothing.
main() {

THEME_DIR="$HOME/.themes/DarkText"
STATE_DIR="$HOME/.local/share/gnome-darktext"
BACKUP="$STATE_DIR/previous-settings"
EXT=/org/gnome/shell/extensions
USER_THEMES=user-theme@gnome-shell-extensions.gcampax.github.com

if [ "$(id -u)" -eq 0 ]; then
  echo "Run this as your normal user, not with sudo." >&2
  exit 1
fi

for tool in dconf gnome-extensions; do
  if ! command -v "$tool" >/dev/null; then
    echo "Missing '$tool'. Install it and run this again." >&2
    exit 1
  fi
done

has_extension() {
  [ -d "$HOME/.local/share/gnome-shell/extensions/$1" ] ||
    [ -d "/usr/share/gnome-shell/extensions/$1" ]
}

if ! has_extension "$USER_THEMES"; then
  echo "User Themes isn't installed. Get it from Extension Manager, then run this again." >&2
  exit 1
fi

while read -r uuid name; do
  has_extension "$uuid" || echo "Note: $name isn't installed. Its settings will apply once you add it."
done <<'EOF'
blur-my-shell@aunetx Blur my Shell
simple-taskbar@sultech Simple Desktop
simple-weather@romanlefler.com SimpleWeather
EOF

# Get the theme file before changing anything: from this folder, or from the web.
NEW_CSS="$(mktemp)"
chmod 644 "$NEW_CSS"
HERE="$(dirname "${BASH_SOURCE[0]:-}")"
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "$HERE/$CSS" ]; then
  cp "$HERE/$CSS" "$NEW_CSS"
elif ! curl -fsSL "$REPO_URL/$CSS" -o "$NEW_CSS"; then
  rm -f "$NEW_CSS"
  echo "Couldn't download the theme. Nothing was changed." >&2
  exit 1
fi

# Every setting this script changes: path, then value ("reset" means the default).
SETTINGS="
/org/gnome/desktop/interface/color-scheme 'prefer-dark'
$EXT/blur-my-shell/panel/pipeline-auto-mode false
$EXT/blur-my-shell/panel/pipeline 'pipeline_default_light'
$EXT/blur-my-shell/panel/gradient-panel reset
$EXT/blur-my-shell/popup/pipeline-auto-mode false
$EXT/blur-my-shell/popup/pipeline 'pipeline_default_light'
$EXT/blur-my-shell/popup/style-popup 0
$EXT/simple-taskbar/panel-theme-follow-system false
$EXT/simple-taskbar/panel-theme 'dark'
$EXT/simple-taskbar/start-menu-follow-panel-theme false
$EXT/simple-taskbar/start-menu-theme 'shell'
$EXT/simple-weather/theme reset
$EXT/user-theme/name 'DarkText'
"

# Remember the old values once, so running this again doesn't overwrite them.
if [ ! -f "$BACKUP" ]; then
  mkdir -p "$STATE_DIR"
  while read -r key _; do
    [ -n "$key" ] || continue
    old="$(dconf read "$key")"
    echo "$key ${old:-reset}"
  done <<<"$SETTINGS" >"$BACKUP.tmp"
  mv "$BACKUP.tmp" "$BACKUP"
fi

mkdir -p "$THEME_DIR/gnome-shell"
mv "$NEW_CSS" "$THEME_DIR/gnome-shell/gnome-shell.css"

# Clear the theme first so GNOME reloads it if it was already selected.
dconf write "$EXT/user-theme/name" "''"

while read -r key value; do
  [ -n "$key" ] || continue
  if [ "$value" = reset ]; then
    dconf reset "$key"
  else
    dconf write "$key" "$value"
  fi
done <<<"$SETTINGS"

gnome-extensions enable "$USER_THEMES" ||
  echo "Couldn't turn on User Themes. Turn it on in Extension Manager."

echo
echo "DarkText is installed. Log out and back in to finish."
}

main

#!/usr/bin/env bash
# Installs Twilight-Yaru and the extension settings it needs.
# Works from a copy of the repo (./install.sh) or straight from the web (curl ... | bash).
# Safe to run again after an update. Undo everything with uninstall.sh
set -euo pipefail

REPO_URL="${DARKTEXT_URL:-https://raw.githubusercontent.com/Soloredis/Gnome-Twilight-Yaru-Theme/main}"
CSS=theme/Twilight-Yaru/gnome-shell/gnome-shell.css
APP_CSS=theme/gtk-4.0/tweaks.css

# Everything runs inside main, so a download that gets cut off does nothing.
main() {

THEME=Twilight-Yaru
THEME_DIR="$HOME/.themes/$THEME"
STATE_DIR="$HOME/.local/share/gnome-darktext"
BACKUP="$STATE_DIR/previous-settings"
EXT=/org/gnome/shell/extensions
GTK_CSS="$HOME/.config/gtk-4.0/gtk.css"
GTK_BEGIN="/* gnome-darktext: begin */"
GTK_END="/* gnome-darktext: end */"
USER_THEMES=user-theme@gnome-shell-extensions.gcampax.github.com
BLUR=blur-my-shell@aunetx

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

extension_dir() {
  local dir
  for dir in "$HOME/.local/share/gnome-shell/extensions/$1" "/usr/share/gnome-shell/extensions/$1"; do
    if [ -d "$dir" ]; then
      echo "$dir"
      return
    fi
  done
  return 1
}

while read -r uuid name; do
  if ! extension_dir "$uuid" >/dev/null; then
    echo "$name isn't installed. Get it from Extension Manager, then run this again." >&2
    exit 1
  fi
done <<EOF
$USER_THEMES User Themes
$BLUR Blur my Shell
EOF

# Blur my Shell treats a theme as light when its path contains "yaru" and not "dark".
case "${THEME_DIR,,}" in
  *dark*) echo "Note: your home folder's name contains 'dark', so Blur my Shell will treat this theme as dark." ;;
esac

while read -r uuid name; do
  extension_dir "$uuid" >/dev/null || echo "Note: $name isn't installed. Its settings will apply once you add it."
done <<'EOF'
simple-taskbar@sultech Simple Desktop
simple-weather@romanlefler.com SimpleWeather
EOF

# Take this theme's block out of gtk.css, leaving anything else in it alone.
remove_app_tweaks() {
  if [ -f "$GTK_CSS" ] && grep -qF "$GTK_BEGIN" "$GTK_CSS" && grep -qF "$GTK_END" "$GTK_CSS"; then
    sed -i --follow-symlinks '\|gnome-darktext: begin|,\|gnome-darktext: end|d' "$GTK_CSS"
  fi
}

# Get the theme files before changing anything: from this folder, or from the web.
NEW_CSS="$(mktemp)"
NEW_APP_CSS="$(mktemp)"
chmod 644 "$NEW_CSS"
HERE="$(dirname "${BASH_SOURCE[0]:-}")"
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "$HERE/$CSS" ]; then
  cp "$HERE/$CSS" "$NEW_CSS"
  cp "$HERE/$APP_CSS" "$NEW_APP_CSS"
elif ! curl -fsSL "$REPO_URL/$CSS" -o "$NEW_CSS" ||
  ! curl -fsSL "$REPO_URL/$APP_CSS" -o "$NEW_APP_CSS"; then
  rm -f "$NEW_CSS" "$NEW_APP_CSS"
  echo "Couldn't download the theme. Nothing was changed." >&2
  exit 1
fi

# Every setting this script changes: path, then value ("reset" means the default).
SETTINGS="
/org/gnome/desktop/interface/color-scheme 'prefer-dark'
$EXT/blur-my-shell/panel/pipeline-auto-mode reset
$EXT/blur-my-shell/panel/pipeline reset
$EXT/blur-my-shell/panel/gradient-panel reset
$EXT/blur-my-shell/popup/pipeline-auto-mode reset
$EXT/blur-my-shell/popup/pipeline reset
$EXT/blur-my-shell/popup/style-popup reset
$EXT/blur-my-shell/dash-to-dock/pipeline-auto-mode reset
$EXT/blur-my-shell/dash-to-dock/pipeline reset
$EXT/blur-my-shell/dash-to-dock/style-dash-to-dock reset
$EXT/blur-my-shell/applications/pipeline-auto-mode false
$EXT/blur-my-shell/overview/pipeline-auto-mode false
$EXT/blur-my-shell/overview/pipeline reset
$EXT/blur-my-shell/panel/unblur-in-overview false
$EXT/blur-my-shell/screenshot/pipeline-auto-mode false
$EXT/blur-my-shell/screenshot/pipeline reset
$EXT/simple-taskbar/panel-theme-follow-system false
$EXT/simple-taskbar/panel-theme 'dark'
$EXT/simple-taskbar/custom-panel-color-enabled true
$EXT/simple-taskbar/custom-panel-color '#ffffff'
$EXT/simple-taskbar/transparency-enabled true
$EXT/simple-taskbar/transparency-level 50
$EXT/simple-taskbar/taskbar-floating true
$EXT/simple-taskbar/taskbar-corner-radius 14
$EXT/simple-taskbar/start-button-custom-icon 'theme:app-grid'
$EXT/simple-taskbar/show-start-button-separator true
$EXT/simple-taskbar/activities-button-visible false
$EXT/simple-taskbar/start-menu-super-key false
$EXT/simple-taskbar/start-menu-follow-panel-theme false
$EXT/simple-taskbar/start-menu-theme 'shell'
$EXT/simple-weather/theme reset
$EXT/user-theme/name '$THEME'
"

# If the other look is installed, put back what it changed before applying this one.
# Otherwise its settings would be saved here as "yours" and never get undone.
undo_look() {
  local dir="$HOME/.local/share/$1" marker="$2" name="$3" key value
  local css="$HOME/.config/gtk-4.0/gtk.css"
  local mode_change=/org/gnome/shell/extensions/simple-taskbar/panel-profile-transition
  [ -f "$dir/previous-settings" ] || return 0
  echo
  echo "Switching from $name. Undoing its settings first."
  dconf write "$mode_change" true
  while read -r key value; do
    [ -n "$key" ] || continue
    if [ "$value" = reset ]; then
      dconf reset "$key"
    else
      dconf write "$key" "$value"
    fi
  done <"$dir/previous-settings"
  dconf reset "$mode_change"
  if [ -f "$css" ] && grep -q "$marker: begin" "$css" && grep -q "$marker: end" "$css"; then
    sed -i --follow-symlinks "/$marker: begin/,/$marker: end/d" "$css"
  fi
  if [ -f "$dir/previous-app-tweaks.css" ]; then
    mkdir -p "$(dirname "$css")"
    cat "$dir/previous-app-tweaks.css" >>"$css"
  fi
  rm -f "$dir/previous-settings" "$dir/previous-app-tweaks.css"
  rmdir "$dir" 2>/dev/null || true
}
undo_look macos-style-gnome macos-style-gnome MacOS-Style-Gnome

# If Simple Desktop is in another mode, such as a top bar with a dock, switch it
# back to a taskbar and clear the sizes that mode set.
BAR=$EXT/simple-taskbar
if [ "$(dconf read "$BAR/default-gnome-panel")" = true ]; then
  SETTINGS+="$BAR/active-panel-mode 'taskbar'
$BAR/default-gnome-panel false
$BAR/macos-dock-theme-enabled false
$BAR/dock/dock-mode false
$BAR/panel-position 'bottom'
"
  for key in panel-height panel-button-padding clock-position icon-size hide-dash-enabled \
    launch-to-desktop-enabled show-desktop-button-visible show-pinned-app-separator \
    subtle-screen-indicators windows-start-menu-enabled gnome-start-button-visible spotlight-enabled; do
    SETTINGS+="$BAR/$key reset
"
  done
fi

# Remember each old value once, so running this again doesn't overwrite it.
mkdir -p "$STATE_DIR"
touch "$BACKUP"
while read -r key _; do
  [ -n "$key" ] || continue
  if ! grep -q "^$key " "$BACKUP"; then
    old="$(dconf read "$key")"
    echo "$key ${old:-reset}" >>"$BACKUP"
  fi
done <<<"$SETTINGS"

mkdir -p "$THEME_DIR/gnome-shell"
mv "$NEW_CSS" "$THEME_DIR/gnome-shell/gnome-shell.css"

# Add the Files and Settings tweaks, replacing the block from an earlier run.
mkdir -p "$(dirname "$GTK_CSS")"
remove_app_tweaks
# These came from my earlier guide. Keep a copy so uninstalling can put them back.
if [ -f "$GTK_CSS" ] && grep -q "Custom tweaks: begin" "$GTK_CSS" && grep -q "Custom tweaks: end" "$GTK_CSS"; then
  sed -n '/Custom tweaks: begin/,/Custom tweaks: end/p' "$GTK_CSS" >>"$STATE_DIR/previous-app-tweaks.css"
  sed -i --follow-symlinks '/Custom tweaks: begin/,/Custom tweaks: end/d' "$GTK_CSS"
fi
if [ -s "$GTK_CSS" ] && [ -n "$(tail -c 1 "$GTK_CSS")" ]; then
  echo >>"$GTK_CSS"
fi
{
  echo "$GTK_BEGIN"
  cat "$NEW_APP_CSS"
  echo "$GTK_END"
} >>"$GTK_CSS"
rm -f "$NEW_APP_CSS"

# Remove the folders this theme used under its earlier names.
for old_name in DarkText LightBlur-Yaru; do
  rm -f "$HOME/.themes/$old_name/gnome-shell/gnome-shell.css"
  rmdir "$HOME/.themes/$old_name/gnome-shell" "$HOME/.themes/$old_name" 2>/dev/null || true
done

# Clear the theme first so GNOME reloads it if it was already selected.
dconf write "$EXT/user-theme/name" "''"

# Stops Simple Desktop swapping its own saved settings in halfway through.
dconf write "$BAR/panel-profile-transition" true
while read -r key value; do
  [ -n "$key" ] || continue
  if [ "$value" = reset ]; then
    dconf reset "$key"
  else
    dconf write "$key" "$value"
  fi
done <<<"$SETTINGS"
dconf reset "$BAR/panel-profile-transition"

# full.sh turns on every extension itself.
if [ -z "${DARKTEXT_FULL:-}" ]; then
  gnome-extensions enable "$USER_THEMES" ||
    echo "Couldn't turn on User Themes. Turn it on in Extension Manager."
fi

if [ -d /usr/share/gnome-shell/extensions/ubuntu-dock@ubuntu.com ]; then
  echo
  echo "Ubuntu: its own dock will show as well as Simple Desktop's taskbar. To turn it off:"
  echo "  gnome-extensions disable ubuntu-dock@ubuntu.com"
fi

echo
if [ -z "${DARKTEXT_FULL:-}" ]; then
  echo "Twilight-Yaru is installed. Log out and back in to finish."
else
  echo "Theme installed."
fi
}

main

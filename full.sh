#!/usr/bin/env bash
# The full setup: downloads every extension, installs Twilight-Yaru,
# then applies the rest of the settings. Undo the settings with uninstall.sh
#
# Options:
#   --no-desktop   Leave general GNOME settings alone (accent, buttons, shortcuts)
set -euo pipefail

REPO_URL="${DARKTEXT_URL:-https://raw.githubusercontent.com/Soloredis/Gnome-Twilight-Yaru-Theme/main}"
EGO_URL="${EGO_URL:-https://extensions.gnome.org}"

# Everything runs inside main, so a download that gets cut off does nothing.
main() {

desktop=yes
for arg in "$@"; do
  case "$arg" in
    --no-desktop) desktop=no ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

STATE_DIR="$HOME/.local/share/gnome-darktext"
BACKUP="$STATE_DIR/previous-settings"
EXT=/org/gnome/shell/extensions
ENABLED=/org/gnome/shell/enabled-extensions
DISABLED=/org/gnome/shell/disabled-extensions
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

if [ "$(id -u)" -eq 0 ]; then
  echo "Run this as your normal user, not with sudo." >&2
  exit 1
fi

for tool in curl dconf gnome-extensions gnome-shell; do
  if ! command -v "$tool" >/dev/null; then
    echo "Missing '$tool'. Install it and run this again." >&2
    exit 1
  fi
done

# "GNOME Shell 51.1" -> 51
gnome_version="$(gnome-shell --version | grep -oE '[0-9]+' | head -n 1)"

installed() {
  [ -d "$HOME/.local/share/gnome-shell/extensions/$1" ] ||
    [ -d "/usr/share/gnome-shell/extensions/$1" ]
}

# Download an extension from extensions.gnome.org, matched to this GNOME version.
download() {
  local info path
  info="$(curl -fsSL "$EGO_URL/extension-info/?uuid=$1&shell_version=$gnome_version")" || return 1
  path="$(grep -oE '"download_url": *"[^"]+"' <<<"$info" | cut -d'"' -f4)" || return 1
  curl -fsSL "$EGO_URL$path" -o "$TMP/extension.zip" || return 1
  gnome-extensions install --force "$TMP/extension.zip" || return 1
}

echo "Extensions for GNOME $gnome_version:"
ready=()
while read -r uuid need name; do
  # Ubuntu ships its own copy of this one, and two at once would clash.
  if [ "$uuid" = appindicatorsupport@rgcjonas.gmail.com ] && installed ubuntu-appindicators@ubuntu.com; then
    echo "  skipped    $name (Ubuntu has its own)"
    continue
  fi
  if installed "$uuid"; then
    echo "  have it    $name"
  elif download "$uuid" </dev/null 2>"$TMP/error"; then
    echo "  installed  $name"
  elif [ "$need" = required ]; then
    echo "  FAILED     $name" >&2
    cat "$TMP/error" >&2
    echo "The theme needs $name, so setup stopped. No settings were changed." >&2
    exit 1
  else
    echo "  not found  $name (no version for GNOME $gnome_version, or the download failed)"
    continue
  fi
  ready+=("$uuid")
done <<'EOF'
user-theme@gnome-shell-extensions.gcampax.github.com required User Themes
blur-my-shell@aunetx required Blur my Shell
simple-taskbar@sultech optional Simple Desktop
simple-weather@romanlefler.com optional SimpleWeather
just-perfection-desktop@just-perfection optional Just Perfection
gnome-mosaic@jardon.github.com optional Mosaic
rounded-window-corners@ztrahmet.github.io optional Rounded Window Corners Native
appindicatorsupport@rgcjonas.gmail.com optional AppIndicator Support
workspace-indicator@gnome-shell-extensions.gcampax.github.com optional Workspace Indicator
caffeine@patapon.info optional Caffeine
EOF

# Path, then value ("reset" means the default).
SETTINGS="
/org/gnome/shell/disable-user-extensions false
$EXT/blur-my-shell/panel/static-blur false
$EXT/blur-my-shell/dash-to-dock/static-blur false
$EXT/blur-my-shell/appfolder/style-dialogs reset
$EXT/blur-my-shell/appfolder/override-background false
$EXT/blur-my-shell/popup/pipeline-dialog-backdrop 'pipeline_default'
$EXT/blur-my-shell/applications/blur false
$EXT/just-perfection/activities-button false
$EXT/just-perfection/events-button false
$EXT/just-perfection/weather false
$EXT/just-perfection/world-clock false
$EXT/just-perfection/double-super-to-appgrid false
$EXT/just-perfection/startup-status 0
$EXT/just-perfection/workspace-switcher-should-show true
$EXT/just-perfection/workspace-switcher-size 14
$EXT/gnome-mosaic/tile-by-default true
$EXT/gnome-mosaic/show-indicator false
$EXT/gnome-mosaic/gap-inner uint32 2
$EXT/gnome-mosaic/gap-outer uint32 2
$EXT/gnome-mosaic/active-hint-border-width uint32 4
$EXT/gnome-mosaic/focus-left ['<Alt>Left']
$EXT/gnome-mosaic/focus-right ['<Alt>Right']
$EXT/gnome-mosaic/focus-up ['<Alt>Up']
$EXT/gnome-mosaic/focus-down ['<Alt>Down']
$EXT/gnome-mosaic/tile-orientation ['<Shift><Super>o']
$EXT/gnome-mosaic/resize-grow-left @as []
$EXT/gnome-mosaic/resize-grow-right @as []
$EXT/gnome-mosaic/resize-grow-up @as []
$EXT/gnome-mosaic/resize-grow-down @as []
$EXT/gnome-mosaic/resize-shrink-left @as []
$EXT/gnome-mosaic/resize-shrink-right @as []
$EXT/gnome-mosaic/resize-shrink-up @as []
$EXT/gnome-mosaic/resize-shrink-down @as []
$EXT/simple-weather/panel-box 'left'
$EXT/simple-weather/panel-offset 100.0
$EXT/simple-weather/unit-preset 'us'
$EXT/simple-taskbar/workspace-scroll-action 'do-nothing'
$EXT/simple-taskbar/scroll-icon-action 'do-nothing'
$EXT/simple-taskbar/task-manager-app 'org.gnome.SystemMonitor.desktop'
$EXT/simple-taskbar/start-menu-pinned-apps ['discord.desktop', 'com.unity.UnityHub.desktop', 'com.jetbrains.Rider.desktop', 'org.gnome.TextEditor.desktop', 'org.kde.krita.desktop', 'com.bitwig.BitwigStudio.desktop', 'org.gnome.Characters.desktop', 'org.gnome.Calculator.desktop', 'org.gnome.clocks.desktop', 'com.mattjakeman.ExtensionManager.desktop', 'org.gnome.SystemMonitor.desktop', 'org.gnome.Logs.desktop', 'org.libreoffice.LibreOffice.base.desktop', 'org.libreoffice.LibreOffice.calc.desktop', 'org.libreoffice.LibreOffice.impress.desktop', 'org.libreoffice.LibreOffice.draw.desktop', 'arch-update.desktop', 'org.gnome.Software.desktop', 'io.github.kolunmi.Bazaar.desktop']
"

if [ "$desktop" = yes ]; then
  SETTINGS+="
/org/gnome/desktop/interface/accent-color 'teal'
/org/gnome/desktop/interface/enable-hot-corners false
/org/gnome/desktop/wm/preferences/button-layout 'appmenu:minimize,maximize,close'
/org/gnome/desktop/wm/keybindings/close ['<Alt>q']
/org/gnome/desktop/wm/keybindings/minimize ['<Alt>h']
/org/gnome/shell/keybindings/show-screenshot-ui ['<Shift><Super>s']
/org/gnome/mutter/edge-tiling false
"
  # Only pick the icon theme if it's there, otherwise icons would go missing.
  for dir in "$HOME/.local/share/icons" "$HOME/.icons" /usr/share/icons; do
    if [ -d "$dir/Adwair" ]; then
      SETTINGS+="/org/gnome/desktop/interface/icon-theme 'Adwair'
"
      break
    fi
  done
fi

# Get the theme installer before changing any settings.
HERE="$(dirname "${BASH_SOURCE[0]:-}")"
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "$HERE/install.sh" ]; then
  THEME_INSTALLER="$HERE/install.sh"
else
  THEME_INSTALLER="$TMP/install.sh"
  if ! curl -fsSL "$REPO_URL/install.sh" -o "$THEME_INSTALLER"; then
    echo "Couldn't download the theme installer. No settings were changed." >&2
    exit 1
  fi
fi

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

# Remember each old value once, so running this again doesn't overwrite it.
remember() {
  local old
  if ! grep -q "^$1 " "$BACKUP"; then
    old="$(dconf read "$1")"
    echo "$1 ${old:-reset}" >>"$BACKUP"
  fi
}
mkdir -p "$STATE_DIR"
touch "$BACKUP"
remember "$ENABLED"
remember "$DISABLED"
while read -r key _; do
  [ -n "$key" ] || continue
  remember "$key"
done <<<"$SETTINGS"

echo
if ! DARKTEXT_FULL=1 bash "$THEME_INSTALLER"; then
  echo "The theme didn't install, so the other settings were left alone." >&2
  exit 1
fi

while read -r key value; do
  [ -n "$key" ] || continue
  if [ "$value" = reset ]; then
    dconf reset "$key"
  else
    dconf write "$key" "$value"
  fi
done <<<"$SETTINGS"

# Turn the extensions on. New ones can't be enabled the usual way until the next login.
list="$(dconf read "$ENABLED")"
list="${list#@as }"
list="${list#[}"
list="${list%]}"
# These belong to MacOS-Style-Gnome and would get in the way here.
for uuid in globalmenu@ShiroOSL.github.io sanket@narkagni; do
  list="$(sed "s/'$uuid'\(, \)\{0,1\}//; s/, $//" <<<"$list")"
done
for uuid in "${ready[@]}"; do
  case "$list" in
    *"'$uuid'"*) ;;
    *) list="${list:+$list, }'$uuid'" ;;
  esac
done
dconf write "$ENABLED" "[$list]"

# GNOME also keeps a list of extensions you've turned off, and it wins over the
# list above. Take these ones off it, or they'd stay off.
list="$(dconf read "$DISABLED")"
list="${list#@as }"
list="${list#[}"
list="${list%]}"
for uuid in "${ready[@]}"; do
  list="$(sed "s/'$uuid'\(, \)\{0,1\}//; s/, $//" <<<"$list")"
done
if [ -n "$list" ]; then
  dconf write "$DISABLED" "[$list]"
else
  dconf reset "$DISABLED"
fi

if [ -d /usr/share/gnome-shell/extensions/tiling-assistant@ubuntu.com ]; then
  echo
  echo "Ubuntu: Enhanced Tiling does the same job as Mosaic, and the two can clash. To turn it off:"
  echo "  gnome-extensions disable tiling-assistant@ubuntu.com"
fi

echo
echo "All done. Log out and back in to finish, then set your city in SimpleWeather."
}

main "$@"

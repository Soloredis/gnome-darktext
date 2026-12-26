# Twilight-Yaru for GNOME

Dark text on a light, blurred panel and popups, while your apps stay in dark mode.

![My desktop, with a light blurred taskbar and dark apps](screenshots/desktop.jpg)

GNOME has one light/dark switch for everything. This keeps it on dark for apps and gives only the shell (taskbar, calendar, notifications, Quick Settings, weather) dark text. Sidebar icons in Files and Settings follow your accent colour too.

This isn't Ubuntu's Yaru theme. The name is there because [Blur my Shell needs it](#how-does-the-theme-control-blur-my-shell).

Made for GNOME 51. Other versions may work but haven't been tried.

It comes in two parts. **Part 2 is optional**, and it includes Part 1, so you only run one command.

| | [Part 1: Theme only](#part-1-theme-only) | [Part 2: Full setup](#part-2-full-setup-optional) |
| --- | --- | --- |
| **For** | You like the look | You want my whole desktop |
| **Extensions** | You install four | It downloads all ten |
| **Changes** | The look of the panel, popups, taskbar, Files and Settings | That, plus tiling, shortcuts and other personal choices |
| **Command** | `install.sh` | `full.sh` |

**Already using my MacOS-Style-Gnome look?** Follow [Switching looks](#switching-looks) first.

## Part 1: Theme only

![Start menu](screenshots/start-menu.jpg)

| Calendar | Quick Settings |
| --- | --- |
| ![Calendar and notifications](screenshots/calendar.jpg) | ![Quick Settings](screenshots/quick-settings.jpg) |

| Weather | Search |
| --- | --- |
| ![Weather popup](screenshots/weather.jpg) | ![Overview search](screenshots/search.jpg) |

**Sidebar icons follow your accent colour.** This is yellow:

![Files and Settings with yellow sidebar icons](screenshots/accent.jpg)

### Install

**1. Install these extensions** from [Extension Manager](https://flathub.org/apps/com.mattjakeman.ExtensionManager) and turn them on:

| Extension | What it does here |
| --- | --- |
| User Themes | Loads the theme (required) |
| Blur my Shell | The light blur (required) |
| Simple Desktop (Simple Taskbar) | The taskbar and start menu |
| SimpleWeather | The weather popup (optional) |

**2. Paste this into a terminal:**

```bash
curl -fsSL https://raw.githubusercontent.com/Soloredis/Gnome-Twilight-Yaru-Theme/main/install.sh | bash
```

**3. Log out and back in.**

The installers save your current values for every setting they change, so you can undo it later.

That's everything for the theme. You can stop here.

## Part 2: Full setup (optional)

Skip this if you only want the look. This is my own desktop, so it's opinionated. It changes shortcuts and turns on automatic tiling. Read the lists below first.

![My desktop with workspace previews in the taskbar](screenshots/workspaces.jpg)

You don't need to run Part 1 first or install any extensions yourself. This does both.

```bash
curl -fsSL https://raw.githubusercontent.com/Soloredis/Gnome-Twilight-Yaru-Theme/main/full.sh | bash
```

Log out and back in, then set your city in SimpleWeather.

To leave general GNOME settings alone (accent colour, window buttons, shortcuts and so on), use this instead:

```bash
curl -fsSL https://raw.githubusercontent.com/Soloredis/Gnome-Twilight-Yaru-Theme/main/full.sh | bash -s -- --no-desktop
```

It downloads the extensions from [extensions.gnome.org](https://extensions.gnome.org), matched to your GNOME version, and skips any you already have. If an optional one isn't available for your version, it tells you and carries on.

### Extensions

User Themes, Blur my Shell, Simple Desktop, SimpleWeather, Just Perfection, Mosaic, Rounded Window Corners Native, AppIndicator and KStatusNotifierItem Support, Workspace Indicator (the workspace previews in the taskbar), and Caffeine (keeps the screen awake).

### Settings on top of the theme

| Where | What |
| --- | --- |
| Just Perfection | Hides Activities, and the events, weather and world clocks in the calendar. Starts on the desktop. Workspace previews always show in the overview, at 14%. Double-tapping Super no longer opens the app grid. |
| Mosaic | Tiles windows automatically, 2 px gaps, 4 px border, no panel icon, resize shortcuts off |
| Blur my Shell | No blur behind apps. Panel and dock blur whatever is behind them, not just the wallpaper. |
| SimpleWeather | Left side of the panel, US units |
| Simple Desktop | My pinned apps in the start menu, and System Monitor as the task manager. Scrolling over the taskbar no longer switches workspaces, as the workspace previews do that |
| GNOME | Teal accent, minimise and maximise buttons, no hot corner, no edge tiling (Mosaic does that) |

### Shortcuts

| Keys | Does |
| --- | --- |
| `Alt` + arrows | Move focus between windows |
| `Alt` + `Q` | Close window |
| `Alt` + `H` | Minimise window |
| `Super` + `Shift` + `S` | Screenshot |
| `Super` + `Shift` + `O` | Change tile direction |

`Alt` + `Left` and `Alt` + `Right` normally mean Back and Forward in browsers and Files. With this setup they move between windows instead.

### Icons

I use [Adwair](https://github.com/kusaida/Adwair). It isn't downloaded for you. If you install it first, the full setup selects it.

## Ubuntu + GNOME 50

Ubuntu adds its own dock and tiling, and both get in the way here. I suggest turning them off:

**Ubuntu Dock**, for both the theme and the full setup. Otherwise you'll have a dock and a taskbar.

```bash
gnome-extensions disable ubuntu-dock@ubuntu.com
```

**Enhanced Tiling**, for the full setup. It does the same job as Mosaic, and the two can clash.

```bash
gnome-extensions disable tiling-assistant@ubuntu.com
```

**Rounded corners on GNOME 50** (Ubuntu 26.04). The full setup installs Rounded Window Corners Native. If it doesn't work properly on GNOME 50, use [Rounded Window Corners Reborn](https://extensions.gnome.org/extension/7048/rounded-window-corners-reborn/) instead. Turn Native off first, so you aren't running both:

```bash
gnome-extensions disable rounded-window-corners@ztrahmet.github.io
```

Then install Reborn from Extension Manager.

To get any of these back, run the same command with `enable`. The installers remind you about the dock and Enhanced Tiling, but don't turn them off for you. I haven't tested this on Ubuntu.

## Update

Run the same install command again.

## Switching looks

I have two setups: [Twilight-Yaru](https://github.com/Soloredis/Gnome-Twilight-Yaru-Theme) (light blurred taskbar, dark text) and [MacOS-Style-Gnome](https://github.com/Soloredis/MacOS-Style-Gnome) (top bar and dock).

**Log out in between.** Going straight from one to the other can break tiling and leave extensions stuck off until you log out.

To go from Twilight-Yaru to MacOS-Style-Gnome:

**1. Remove this look and its extensions:**

```bash
curl -fsSL https://raw.githubusercontent.com/Soloredis/Gnome-Twilight-Yaru-Theme/main/uninstall.sh | bash -s -- --remove-extensions
```

This deletes every extension on the list above, **including any you already had before**. Extensions that came with your system are left alone.

**2. Log out and back in.**

**3. Install the other look:**

```bash
curl -fsSL https://raw.githubusercontent.com/Soloredis/MacOS-Style-Gnome/main/install.sh | bash
```

**4. Log out and back in again.**

Going the other way? Follow the [same steps in the MacOS-Style-Gnome README](https://github.com/Soloredis/MacOS-Style-Gnome#switching-looks).

## Uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/Soloredis/Gnome-Twilight-Yaru-Theme/main/uninstall.sh | bash
```

This works for both parts. It removes the theme and puts your old settings back. The extensions stay on your computer, but any that the full setup turned on are turned off again.

**To delete the extensions as well:**

```bash
curl -fsSL https://raw.githubusercontent.com/Soloredis/Gnome-Twilight-Yaru-Theme/main/uninstall.sh | bash -s -- --remove-extensions
```

This deletes every extension on the list above, **including any you already had before**. Extensions that came with your system are left alone.

Log out and back in either way.

## What the theme installer changes

You don't need to do any of this by hand. It's here so you can check it, or fix one thing without running the installer again.

| Where | Setting | Value |
| --- | --- | --- |
| Settings → Appearance | Style | Dark |
| User Themes | Theme | Twilight-Yaru |
| Blur my Shell → Panel, Popups, Dock | Pipeline and styling | Defaults |
| Blur my Shell → Panel | Disable in overview | Off |
| Blur my Shell → Applications | Follow system theme | Off |
| Blur my Shell → Overview → Background | Follow system theme | Off |
| | Pipeline | Default |
| Blur my Shell → Screenshot | Follow system theme | Off |
| | Pipeline | Default |
| Simple Desktop → Appearance | Theme | **Dark** |
| | Background fill | Color, white |
| | Transparency | Fixed, 50% |
| Simple Desktop | Floating taskbar | On, corner radius 14 |
| | Start button | App grid icon, with a separator |
| | Activities button | Hidden |
| | Super key opens the start menu | Off, so it opens the overview |
| Simple Desktop → Start Menu → Start Menu Options | Match Taskbar Theme | **Off** |
| | Start Menu Theme | GNOME Shell |
| SimpleWeather → Details | Theme | System |
| Files and Settings | Sidebar icons | Accent colour |
| | List hover | Slightly stronger |
| Files | Sidebar | Slightly see-through |

The Files and Settings changes go in a marked block in `~/.config/gtk-4.0/gtk.css`. Anything else in that file is left alone, and uninstalling removes only that block.

### How does the theme control Blur my Shell?

Blur my Shell's automatic mode picks light or dark styling. Normally that follows the system, but it makes an exception for Ubuntu's Yaru themes and goes by the theme's name instead. This theme has "Yaru" in its folder name, so automatic mode sees it as light, and the panel, popups and dock get light blur with dark text at their default settings.

It isn't Ubuntu's Yaru theme and contains nothing from it. **Don't rename the folder**, and don't add "dark" to its name, or this stops working.

Four settings still need changing, and the installer does it:

- **Applications:** without this, app windows would get a light blur behind dark apps.
- **Overview background:** without this, it would turn light. If you'd like it light, turn **Follow system theme** back on.
- **Screenshot:** without this, the background would turn light when you pick a window to capture.
- **Panel, Disable in overview:** the panel normally loses its blur in the overview, which would leave dark text on a dark background.

### Why is Simple Desktop set to Dark?

It looks backwards, but it's what makes the taskbar match the popups. On Light, or on System with this theme, Simple Desktop adds its own white layer over the blur, and the taskbar ends up much whiter than everything else. On Dark it doesn't add that layer, and this theme supplies the dark text.

### Why a white background if the taskbar is blurred?

It's only for the moment after you log in. Blur my Shell waits until GNOME has finished starting, and until then Simple Desktop draws its own background, which is dark on the Dark theme. White at 50% is close to the finished look, so you don't see a dark flash. Once the blur starts, these two settings are ignored, and Simple Desktop greys them out.

### What about the start menu?

Setting the taskbar to Dark is only meant to fix the taskbar. The start menu has its own theme setting, and **GNOME Shell** is the right choice because this theme makes the shell light.

That setting only counts when **Match Taskbar Theme** is off, so the installer turns it off. Otherwise the menu copies the taskbar's theme instead.

## Troubleshooting

**Nothing changed.** Log out and back in. Then check that User Themes is on and **Twilight-Yaru** is selected in its settings.

**The calendar text is white.** In Blur my Shell's Popups settings, set **Inner element styling** to **Automatic** and turn on **Follow system theme**, then check that the theme is still in a folder called `Twilight-Yaru`. If a newer Blur my Shell no longer does this, set the styling to **Light** by hand.

**The taskbar is much whiter than the popups.** Set Simple Desktop's theme to **Dark**.

**The start menu is dark.** In Simple Desktop's start menu options, turn off **Match Taskbar Theme** and set **Start Menu Theme** to **GNOME Shell**.

**Some weather text is white.** Turn SimpleWeather off and on again. It picks some colours when it starts, which can be before the theme loads.

**Window previews on the taskbar are dark.** That's expected. Simple Desktop sets those colours itself, and a theme can't override them.

**Text went white after an update.** An extension or GNOME probably renamed something. Check for a newer version of this theme, or uninstall to go back.

## Customise

Clone the repo first. The panel and popups are in `theme/Twilight-Yaru/gnome-shell/gnome-shell.css`:

- **Text colour:** change `#222226`.
- **Weather card:** change `0.35`. Lower shows more blur, higher is whiter.

The Files and Settings changes are in `theme/gtk-4.0/tweaks.css`:

- **Files sidebar:** change `0.95`. Lower is more see-through.

Run `./install.sh` afterwards to apply it.

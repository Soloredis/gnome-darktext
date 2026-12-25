# DarkText for GNOME

Dark text on a light, blurred panel and popups, while your apps stay in dark mode.

![Calendar popup with dark text on a light blur](screenshots/calendar.png)

GNOME has one light/dark switch for everything. This keeps it on dark for apps and gives only the shell (taskbar, calendar, notifications, Quick Settings, weather) dark text.

Made for GNOME 51. Other versions may work but haven't been tried.

## Install

**1. Install these extensions** from [Extension Manager](https://flathub.org/apps/com.mattjakeman.ExtensionManager) and turn them on:

| Extension | What it does here |
| --- | --- |
| User Themes | Loads the theme (required) |
| Blur my Shell | The light blur (required) |
| Simple Desktop (Simple Taskbar) | The taskbar and start menu |
| SimpleWeather | The weather popup (optional) |

**2. Paste this into a terminal:**

```bash
curl -fsSL https://raw.githubusercontent.com/Soloredis/gnome-darktext/main/install.sh | bash
```

**3. Log out and back in.**

The installer saves your current values for every setting it changes, so you can undo it later.

## What the installer changes

You don't need to do any of this by hand. It's here so you can check it, or fix one thing without running the installer again.

| Where | Setting | Value |
| --- | --- | --- |
| Settings → Appearance | Style | Dark |
| User Themes | Theme | LightBlur-Yaru |
| Blur my Shell → Panel, Popups, Dock | Pipeline and styling | Defaults |
| Blur my Shell → Panel | Disable in overview | Off |
| Blur my Shell → Applications | Follow system theme | Off |
| Blur my Shell → Overview → Background | Follow system theme | Off |
| | Pipeline | Default |
| Simple Desktop → Appearance | Theme | **Dark** |
| | Background fill | Color, white |
| | Transparency | Fixed, 50% |
| Simple Desktop → Start Menu → Start Menu Options | Match Taskbar Theme | **Off** |
| | Start Menu Theme | GNOME Shell |
| SimpleWeather → Details | Theme | System |

### How does the theme control Blur my Shell?

Blur my Shell's automatic mode picks light or dark styling. Normally that follows the system, but it makes an exception for Ubuntu's Yaru themes and goes by the theme's name instead. This theme has "Yaru" in its folder name, so automatic mode sees it as light, and the panel, popups and dock get light blur with dark text at their default settings.

It isn't Ubuntu's Yaru theme and contains nothing from it. **Don't rename the folder**, and don't add "dark" to its name, or this stops working.

Three settings still need changing, and the installer does it:

- **Applications:** without this, app windows would get a light blur behind dark apps.
- **Overview background:** without this, it would turn light. If you'd like it light, turn **Follow system theme** back on.
- **Panel, Disable in overview:** the panel normally loses its blur in the overview, which would leave dark text on a dark background.

### Why is Simple Desktop set to Dark?

It looks backwards, but it's what makes the taskbar match the popups. On Light, or on System with this theme, Simple Desktop adds its own white layer over the blur, and the taskbar ends up much whiter than everything else. On Dark it doesn't add that layer, and this theme supplies the dark text.

### Why a white background if the taskbar is blurred?

It's only for the moment after you log in. Blur my Shell waits until GNOME has finished starting, and until then Simple Desktop draws its own background, which is dark on the Dark theme. White at 50% is close to the finished look, so you don't see a dark flash. Once the blur starts, these two settings are ignored, and Simple Desktop greys them out.

### What about the start menu?

Setting the taskbar to Dark is only meant to fix the taskbar. The start menu has its own theme setting, and **GNOME Shell** is the right choice because this theme makes the shell light.

That setting only counts when **Match Taskbar Theme** is off, so the installer turns it off. Otherwise the menu copies the taskbar's theme instead.

## Update

Run the install command again.

## Uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/Soloredis/gnome-darktext/main/uninstall.sh | bash
```

This removes the theme and puts your old settings back. Your extensions stay installed.

## Troubleshooting

**Nothing changed.** Log out and back in. Then check that User Themes is on and **LightBlur-Yaru** is selected in its settings.

**The calendar text is white.** In Blur my Shell's Popups settings, set **Inner element styling** to **Automatic** and turn on **Follow system theme**, then check that the theme is still in a folder called `LightBlur-Yaru`. If a newer Blur my Shell no longer does this, set the styling to **Light** by hand.

**The taskbar is much whiter than the popups.** Set Simple Desktop's theme to **Dark**.

**The start menu is dark.** In Simple Desktop's start menu options, turn off **Match Taskbar Theme** and set **Start Menu Theme** to **GNOME Shell**.

**Some weather text is white.** Turn SimpleWeather off and on again. It picks some colours when it starts, which can be before the theme loads.

**Window previews on the taskbar are dark.** That's expected. Simple Desktop sets those colours itself, and a theme can't override them.

**Text went white after an update.** An extension or GNOME probably renamed something. Check for a newer version of this theme, or uninstall to go back.

## Customise

Clone the repo first. Everything is in `theme/LightBlur-Yaru/gnome-shell/gnome-shell.css`:

- **Text colour:** change `#222226`.
- **Weather card:** change `0.35`. Lower shows more blur, higher is whiter.

Run `./install.sh` afterwards to apply it.

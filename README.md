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
| User Themes | Theme | DarkText |
| Blur my Shell → Panel | Follow system theme | Off |
| | Pipeline | Default (Light mode) |
| Blur my Shell → Popups | Follow system theme | Off |
| | Pipeline | Default (Light mode) |
| | Inner element styling | **Light** |
| Blur my Shell → Dock | Follow system theme | Off |
| | Pipeline | Default (Light mode) |
| | Inner element styling | Light |
| Simple Desktop → Appearance | Theme | **Dark** |
| Simple Desktop → Start Menu → Start Menu Options | Match Taskbar Theme | **Off** |
| | Start Menu Theme | GNOME Shell |
| SimpleWeather → Details | Theme | System |

### Why change Blur my Shell at all?

By default its panel, popups and dock follow the system's light/dark mode, so with dark apps they'd get the dark blur and white text. GNOME themes can't create blur, and they can't override an extension's own text colours, so this part has to be set in Blur my Shell.

### Why is Simple Desktop set to Dark?

It looks backwards, but it's what makes the taskbar match the popups. On Light, or on System with this theme, Simple Desktop adds its own white layer over the blur, and the taskbar ends up much whiter than everything else. On Dark it doesn't add that layer, and this theme supplies the dark text.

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

**Nothing changed.** Log out and back in. Then check that User Themes is on and **DarkText** is selected in its settings.

**The calendar text is white.** In Blur my Shell's Popups settings, set **Inner element styling** to **Light**.

**The taskbar is much whiter than the popups.** Set Simple Desktop's theme to **Dark**.

**The start menu is dark.** In Simple Desktop's start menu options, turn off **Match Taskbar Theme** and set **Start Menu Theme** to **GNOME Shell**.

**Some weather text is white.** Turn SimpleWeather off and on again. It picks some colours when it starts, which can be before the theme loads.

**Window previews on the taskbar are dark.** That's expected. Simple Desktop sets those colours itself, and a theme can't override them.

**Text went white after an update.** An extension or GNOME probably renamed something. Check for a newer version of this theme, or uninstall to go back.

## Customise

Clone the repo first. Everything is in `theme/DarkText/gnome-shell/gnome-shell.css`:

- **Text colour:** change `#222226`.
- **Weather card:** change `0.35`. Lower shows more blur, higher is whiter.

Run `./install.sh` afterwards to apply it.

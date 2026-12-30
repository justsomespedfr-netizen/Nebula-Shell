# Nebula Shell

A [Monolith](https://github.com/apolloKapa/monolith) + Bedrock desktop with real blur behind see-through windows, and colours that follow the wallpaper everywhere, live: the launcher and menus, kitty, Rofi, cava, btop, GTK and Qt apps, and LibreWolf.

What makes it Nebula Shell:

- a settings panel for Wi-Fi, Bluetooth, sound, displays, mouse, wallpaper, widgets, visuals, effects, windows, shortcuts and power
- an app launcher with a planet behind it: the apps you use most on two orbits under it, all of them in a list, and letters that land as you type
- a wallpaper picker where your wallpapers go round the planet
- a big clock and an equaliser on the wallpaper; the equaliser can be the planet too, and then it flies into the logout screen
- a lock screen, a logout animation and a power menu, with your windows orbiting a planet
- shooting stars, dust and clouds in see-through windows and the launcher, and a comet round the focused one
- a circle that opens onto the desktop when you log in
- live wallpapers, in step on every monitor
- a ring of bars behind the planet, and a background that moves, while music plays
- a login screen, if you want it (see below)

## Install

For CachyOS and other Arch-based systems, x86_64:

```bash
curl -fsSL https://raw.githubusercontent.com/justsomespedfr-netizen/Nebula-Shell/main/install.sh | bash
```

It asks before it starts. Then it updates the system, installs the packages it needs, puts the settings in place and adds Bedrock to the login screen. Restart and pick **Bedrock** there.

| Keys | |
| --- | --- |
| Super | app launcher |
| Super+Return | terminal |
| Super+B | LibreWolf |
| Super+E | files |
| Super+W | wallpaper picker |
| Super+N | Nebula Shell, the settings panel |
| Super+Esc | power menu: shut down, sleep, restart |
| Super+Shift+L | log out, with the animation |
| Super+Shift+B | Bluetooth |
| Super+Q | close the window and quit its app |
| Super+Shift+S or Print | screenshot of an area (Ctrl+Print: the whole screen, Shift+Print: edit it first) |
| Super+L | lock |

The rest are in `~/.config/bedrock/config.toml` and `monolith.toml` beside it.

Two options, added at the end like this: `| bash -s -- --no-wallpapers`

- `--no-wallpapers`: one wallpaper, not Monolith's whole collection (213 MB)
- `--no-packages`: only the files, without touching packages

## Update

Run the install command again. Files you changed since are kept in `~/.local/share/bedrock-dotfiles/before-DATE`.

## Nebula's login screen

Optional, because it replaces the login screen you have. It needs `greetd`:

```bash
sudo pacman -S --needed greetd greetd-tuigreet
```

Switch off the login screen you have now (`sddm`, `gdm`, `plasmalogin`...), without `--now`, or your session ends:

```bash
sudo systemctl disable sddm
```

```bash
sudo sh ~/.local/share/nebula-greeter/install.sh
```

It's there from the next restart. If it can't start, a plain text login comes instead. To take it out, add `remove` to the last command and enable your old one again.

## Undo

Your own settings are kept, and this puts them back (take Nebula's login screen out first, if you added it):

```bash
python3 ~/.local/share/bedrock-dotfiles/setup.py --undo
```

Packages stay installed. The command also prints how to take Bedrock off the login screen.

## Good to know

- **Don't use Monolith's own updater.** It would replace the customised Bedrock with the standard one.
- The wallpapers come from [Monolith's own collection](https://github.com/apolloKapa/wallpapers). Put more in `~/Pictures/Wallpapers`, videos too, and pick one with Super+W; the colours follow: the one that stands out most in the picture, and a second that is really in it. A black-and-white picture makes a black-and-white desktop.
- **Monolith's shell doesn't start by itself**: no bar, dock or Settings window. Super+H starts it for the session, and then its keys work too (Super+S: settings, Super+P: all keys). To have it at every login, delete the `autostart` lines in `~/.config/bedrock/config.toml`.
- **Notifications are off**, for every app. To have them back, delete `~/.local/share/dbus-1/services/org.freedesktop.Notifications.service` and install a notification program such as mako.
- In LibreWolf, `resistFingerprinting` is off, because it makes every website light; `fingerprintingProtection` is on in its place. To go back, take those three lines out of `user.js` in your profile and turn `privacy.resistFingerprinting` on in `about:config`.
- **The clock and equaliser** are set, moved to another monitor or turned off in Super+N → Widgets. The planet is one of the equaliser's styles there; with one monitor it stands where the clock is, so turn the clock off or move one of them.
- **Bedrock's endless canvas is off**, windows always tile. To have it back, set `"Super+O" = "mode-next"` in `~/.config/bedrock/config.toml` and run `bedrock msg reload-config`.
- **Live wallpapers and animations** are drawn by the second graphics card, where there is one. On a laptop that costs battery: put `DRI_PRIME=0` in `~/.config/bedrock/session.env` to use the first.
- Nothing locks the screen or puts the computer to sleep by itself.

## What's in here

- `install.sh`: the installer. The files it puts in place are in the [release](https://github.com/justsomespedfr-netizen/Nebula-Shell/releases).
- `src/`: how the installer and the release are made (`build.py --public OWNER/REPO TAG`).
- `patches/`: the source of the changes to Bedrock, Monolith and Strata 8.1.0.

## Credits and licences

- [Monolith, Bedrock and Strata](https://github.com/apolloKapa/monolith) by apolloKapa. The desktop and its programs are GPL-3.0, and the installer's own parts are AGPL-3.0. The Bedrock, Monolith and Strata programs in the release are modified: their source is Monolith's `v8.1.0` tag plus `patches/`.
- [Bibata](https://github.com/ful1e5/Bibata_Cursor) cursors, YAMIS icons, the cava shaders and the fonts belong to their authors, under their own licences.
- Everything else here: GPL-3.0, see `LICENSE`.

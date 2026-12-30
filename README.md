# Nebula Shell

A [Monolith](https://github.com/apolloKapa/monolith) + Bedrock desktop with real blur behind see-through windows, and colours that follow the wallpaper everywhere, live: the launcher and menus, kitty, Rofi, cava, btop, GTK and Qt apps, and LibreWolf.

What makes it Nebula Shell:

- a settings panel for Wi-Fi, Bluetooth, sound, displays, mouse, wallpaper, widgets, visuals, effects, windows, shortcuts and power
- shortcuts you change right there: press one, then the new keys
- game mode: one key turns every effect, blur, widget and the wallpaper off for more speed and free memory, and the same key brings them back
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

For Ubuntu 26.04 and newer, x86_64 (most PCs):

```bash
curl -fsSL https://raw.githubusercontent.com/justsomespedfr-netizen/Nebula-Shell/main/install-ubuntu.sh | bash
```

For Ubuntu 26.04 and newer on 64-bit ARM (Raspberry Pi 4 and 5, ARM laptops). `uname -m` says `aarch64` there:

```bash
curl -fsSL https://raw.githubusercontent.com/justsomespedfr-netizen/Nebula-Shell/main/install-ubuntu-arm.sh | bash
```

They ask before they start. The Arch one updates the system too, as Arch needs. Then it installs the packages it needs, puts the settings in place and adds Bedrock to the login screen. Restart and pick **Bedrock** there (on Ubuntu: the cogwheel, after picking your name).

| Keys | |
| --- | --- |
| Super+Space or Super+Z | app launcher |
| Super+Return | terminal |
| Super+B | LibreWolf |
| Super+E | files |
| Super+W | wallpaper picker |
| Super+N | Nebula Shell, the settings panel |
| Super+G | game mode, and back |
| Super+Esc | power menu: shut down, sleep, restart |
| Super+Shift+L | log out, with the animation |
| Super+Shift+B | Bluetooth |
| Super+Q | close the window and quit its app |
| Super+Shift+S or Print | screenshot of an area (Ctrl+Print: the whole screen, Shift+Print: edit it first) |
| Super+L | lock |

All of them are in Super+N → Shortcuts, where you can change them.

Options, added at the end like this: `| bash -s -- --no-wallpapers`

- `--no-wallpapers`: one wallpaper, not Monolith's whole collection (213 MB)
- `--no-packages`: only the files, without touching packages
- `--no-librewolf` (Ubuntu): without LibreWolf

## Update

Run the install command again. Files you changed since are kept in `~/.local/share/bedrock-dotfiles/before-DATE`, and shortcuts you changed in Nebula Shell stay changed.

## On Ubuntu

- **24.04 and older can't run it**: Bedrock needs newer system libraries. The installer says so and changes nothing.
- Quickshell, awww, matugen, the GTK theme and two fonts aren't in Ubuntu 26.04. They come with the release, built on Ubuntu 26.04 by [`src/ubuntu-extras.sh`](src/ubuntu-extras.sh), and go in your home folder.
- LibreWolf comes from its makers' own package source, which the installer adds with `extrepo`. It asks first.
- **On ARM** every program is compiled for it from the same source. It was tested in an emulated ARM Ubuntu 26.04, not on a real ARM computer yet. On a Raspberry Pi, the effects may be too much for the graphics: Super+G (game mode) turns them all off, and Super+N → Effects one by one.
- After moving to a newer Ubuntu, run the install command again.
- Nebula's login screen (below) is for Arch-based systems for now. Ubuntu's own works.
- It was tested in a clean Ubuntu 26.04, but not on a real Ubuntu computer yet, and 26.10 has not been tried. Please [open an issue](https://github.com/justsomespedfr-netizen/Nebula-Shell/issues) if something is off.

## Nebula's login screen

For Arch-based systems. Optional, because it replaces the login screen you have. It needs `greetd`:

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
- **Monolith's shell doesn't start by itself**: no bar, dock or Settings window, and the keys that only worked with it are taken out. `monolith start` in a terminal starts it for the session. To have it at every login, delete the `autostart` lines in `~/.config/bedrock/config.toml`.
- **Notifications are off**, for every app. To have them back, delete `~/.local/share/dbus-1/services/org.freedesktop.Notifications.service` and install a notification program such as mako.
- In LibreWolf, `resistFingerprinting` is off, because it makes every website light; `fingerprintingProtection` is on in its place. To go back, take those three lines out of `user.js` in your profile and turn `privacy.resistFingerprinting` on in `about:config`.
- **The clock and equaliser** are set, moved to another monitor or turned off in Super+N → Widgets. The planet is one of the equaliser's styles there; with one monitor it stands where the clock is, so turn the clock off or move one of them.
- **Bedrock's endless canvas is off**, windows always tile. To have it back, set `"Super+O" = "mode-next"` in `~/.config/bedrock/config.toml` and run `bedrock msg reload-config`.
- **Live wallpapers and animations** are drawn by the second graphics card, where there is one. On a laptop that costs battery: put `DRI_PRIME=0` in `~/.config/bedrock/session.env` to use the first.
- **Game mode** can give back about 1 GB more on AMD graphics if you let it empty the driver's cache, once: `sudo sh ~/.local/share/nebula-game/memory.sh` (add `--remove` to undo it).
- Nothing locks the screen or puts the computer to sleep by itself.

## What's in here

- `install.sh`, `install-ubuntu.sh` and `install-ubuntu-arm.sh`: the installers. The files they put in place are in the [release](https://github.com/justsomespedfr-netizen/Nebula-Shell/releases).
- `src/`: how the installer and the release are made (`build.py --public OWNER/REPO TAG`; `ubuntu-extras.sh` first, on Ubuntu).
- `patches/`: the source of the changes to Bedrock, Monolith and Strata 8.1.0.

## Credits and licences

- [Monolith, Bedrock and Strata](https://github.com/apolloKapa/monolith) by apolloKapa. The desktop and its programs are GPL-3.0, and the installer's own parts are AGPL-3.0. The Bedrock, Monolith and Strata programs in the release are modified: their source is Monolith's `v8.1.0` tag plus `patches/`.
- [Bibata](https://github.com/ful1e5/Bibata_Cursor) cursors, YAMIS icons, the cava shaders and the fonts belong to their authors, under their own licences.
- For Ubuntu, unchanged: [Quickshell](https://github.com/quickshell-mirror/quickshell) 0.3.2 (LGPL-3.0), [awww](https://codeberg.org/LGFae/awww) 0.12.1 (GPL-3.0), [matugen](https://github.com/InioX/matugen) 4.2.0 (GPL-2.0), [adw-gtk3](https://github.com/lassekongo83/adw-gtk3) 6.5 (LGPL-2.1), JetBrains Mono Nerd Font (OFL-1.1) and Material Symbols (Apache-2.0). Where each source is: `src/ubuntu-extras.sh`.
- [fetch](src/fetch) by areofyl, changed a little: ISC, see `src/fetch/LICENSE`.
- Everything else here: GPL-3.0, see `LICENSE`.

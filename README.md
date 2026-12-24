# Bedrock dotfiles

A [Monolith](https://github.com/apolloKapa/monolith) + Bedrock desktop with real blur behind see-through windows, and colours that follow the wallpaper everywhere, live: the shell, kitty, Rofi, cava, btop, GTK and Qt apps, and LibreWolf.

## Install

For CachyOS and other Arch-based systems, x86_64:

```bash
curl -fsSL https://raw.githubusercontent.com/justsomespedfr-netizen/bedrock-dotfiles/main/install.sh | bash
```

It asks before it starts. Then it updates the system, installs the packages it needs, puts the settings in place and adds Bedrock to the login screen. Restart and pick **Bedrock** there.

| Keys | |
| --- | --- |
| Super | app launcher |
| Super+Return | terminal |
| Super+B | LibreWolf |
| Super+S | settings |
| Super+P | all keys |

Two options, added at the end like this: `| bash -s -- --no-wallpapers`

- `--no-wallpapers`: one wallpaper, not Monolith's whole collection (213 MB)
- `--no-packages`: only the files, without touching packages

## Undo

Your own settings are kept, and this puts them back:

```bash
python3 ~/.local/share/bedrock-dotfiles/setup.py --undo
```

Packages stay installed. The command also prints how to take Bedrock off the login screen.

## Good to know

- **Don't use Monolith's own updater.** It would replace the customised Bedrock with the standard one.
- The wallpapers come from [Monolith's own collection](https://github.com/apolloKapa/wallpapers). Put more in `~/Pictures/Wallpapers` and pick one in Settings; the colours follow.
- Set your city for the weather in Settings → General.

## What's in here

- `install.sh`: the installer. The files it puts in place are in the [release](https://github.com/justsomespedfr-netizen/bedrock-dotfiles/releases).
- `src/`: how the installer and the release are made (`build.py --public OWNER/REPO TAG`).
- `patches/`: the source of the changes to Bedrock, Monolith and Strata 8.1.0.

## Credits and licences

- [Monolith, Bedrock, Strata and Vessel](https://github.com/apolloKapa/monolith) by apolloKapa. The desktop and its programs are GPL-3.0, Vessel is MIT, and the installer's own parts are AGPL-3.0. The Bedrock, Monolith and Strata programs in the release are modified: their source is Monolith's `v8.1.0` tag plus `patches/`.
- [Bibata](https://github.com/ful1e5/Bibata_Cursor) cursors, YAMIS icons, the cava shaders and the fonts belong to their authors, under their own licences.
- Everything else here: GPL-3.0, see `LICENSE`.

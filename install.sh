#!/usr/bin/env bash
# Bedrock desktop, as on the PC: Bedrock + Monolith, live colours, Rofi, kitty, LibreWolf.
# For CachyOS and other Arch-based systems.   curl -fsSL https://raw.githubusercontent.com/justsomespedfr-netizen/Nebula-Shell/main/install.sh | bash
#   ... | bash -s -- --no-wallpapers    with one wallpaper, not Monolith's whole collection (213 MB)
#   ... | bash -s -- --no-packages      the files only
# Undo:  python3 ~/.local/share/bedrock-dotfiles/setup.py --undo
set -euo pipefail

BASE="${BEDROCK_DOTS_URL:-https://github.com/justsomespedfr-netizen/Nebula-Shell/releases/download/v10}"

NEEDED=(
    # Bedrock, Monolith and what they call
    seatd libinput libdisplay-info mesa pixman libxkbcommon libdrm wayland xorg-xwayland libwacom lua libgudev
    xdg-desktop-portal xdg-desktop-portal-wlr xdg-desktop-portal-gtk xdg-utils xdg-terminal-exec gnome-keyring
    python python-gobject python-pillow python-websockets python-jeepney jq curl wget unzip socat bc file git psmisc procps-ng inotify-tools
    matugen imagemagick ffmpeg mpv cava songrec zbar tesseract tesseract-data-eng
    pipewire pipewire-pulse pipewire-alsa wireplumber libpulse pavucontrol pamixer playerctl alsa-utils easyeffects lsp-plugins-lv2
    bluez bluez-utils networkmanager iw brightnessctl ddcutil acpi upower lm_sensors libnotify zenity
    quickshell awww hyprpolkitagent xdg-user-dirs   # the launcher and menus, the wallpaper, password prompts
    gtk4 gtk4-layer-shell libepoxy pciutils   # Nebula's animations and its panel
    wl-clipboard cliphist wl-clip-persist grim slurp satty wf-recorder gpu-screen-recorder swaylock wlsunset wmctrl
    qt5ct qt6ct qt5-wayland qt6-wayland adw-gtk-theme adwaita-icon-theme papirus-icon-theme
    ttf-jetbrains-mono ttf-jetbrains-mono-nerd ttf-material-symbols-variable noto-fonts noto-fonts-cjk noto-fonts-emoji
    # the terminal and launcher
    kitty rofi zsh zsh-autosuggestions zsh-syntax-highlighting zsh-history-substring-search starship fastfetch btop cmatrix
    eza fd ripgrep fzf zoxide git-delta gdu yazi neovim nano gcc pkgconf pango cairo ncurses
    # the browser, and the apps files open in
    librewolf mission-center mousepad loupe zathura zathura-pdf-mupdf file-roller
)

say()  { printf '\n\033[1;34m::\033[0m \033[1m%s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m   %s\033[0m\n' "$*"; }
die()  { printf '\n\033[1;31mStopped:\033[0m %s\n' "$*" >&2; exit 1; }

packages() {
    local ask=() p left=() failed=() have=() gone=()
    # (one of these does the power profiles already; installing another would clash with it)
    pacman -Qq tuned-ppd >/dev/null 2>&1 || pacman -Qq tlp >/dev/null 2>&1 || NEEDED+=(power-profiles-daemon)
    [ -n "$TTY" ] || ask=(--noconfirm)
    say "Packages (this also updates the system: Arch-based systems need both together)"
    sudo pacman -Sy <"$IN" || die "pacman couldn't refresh its package lists. Nothing of yours was changed."
    # (one name the repositories don't have would stop all the others)
    for p in "${NEEDED[@]}"; do
        if pacman -Sp --print-format %n "$p" >/dev/null 2>&1 || pacman -T "$p" >/dev/null; then have+=("$p"); else gone+=("$p"); fi
    done
    [ ${#gone[@]} -eq 0 ] || warn "Not in this system's repositories, left out: ${gone[*]}"
    NEEDED=("${have[@]}")
    if ! sudo pacman -Su --needed "${ask[@]}" "${NEEDED[@]}" <"$IN"; then
        for p in "${NEEDED[@]}"; do pacman -T "$p" >/dev/null || left+=("$p"); done
        [ ${#left[@]} -gt 0 ] || die "pacman couldn't update the system. Its message is above; nothing of yours was changed."
        if [ -n "$TTY" ]; then
            read -rp "   ${#left[@]} packages are missing. Try them one at a time? [Y/n] " a <"$IN" || a=n
            case "$a" in [Nn]*) die "nothing of yours was changed." ;; esac
        fi
        for p in "${left[@]}"; do sudo pacman -S --needed --noconfirm "$p" <"$IN" || failed+=("$p"); done
        [ ${#failed[@]} -eq 0 ] || warn "Couldn't install: ${failed[*]}"
    fi
}

root_file() {   # FROM TO MODE
    cmp -s "$1" "$2" && return 0
    if [ -e "$2" ]; then
        [ -e "$STATE/original-root$2" ] || { mkdir -p "$(dirname "$STATE/original-root$2")"; cp "$2" "$STATE/original-root$2"; }
    fi
    sudo install -Dm"$3" "$1" "$2"
}

main() {
    local pkgs=1 a tmp free
    local walls=1
    for a in "$@"; do
        case "$a" in
            --no-wallpapers) walls= ;;
            --no-packages) pkgs= ;;
            *) die "unknown option: $a" ;;
        esac
    done
    [ "$(id -u)" != 0 ] || die "run this as yourself, not root. It asks for your password when it needs it."
    command -v pacman >/dev/null || die "this is for CachyOS and other Arch-based systems. For Ubuntu there's install-ubuntu.sh."
    [ "$(uname -m)" = x86_64 ] || die "this one is for x86_64 computers. For Ubuntu on ARM there's install-ubuntu-arm.sh."
    case "$BASE" in http://* | https://*) ;; *) die "no download address: set BEDROCK_DOTS_URL" ;; esac
    # (piped into bash, this script is the input: questions go to the terminal itself)
    TTY=; IN=/dev/null
    if { : </dev/tty; } 2>/dev/null; then TTY=1; IN=/dev/tty; fi
    STATE="$HOME/.local/share/bedrock-dotfiles"
    free=$(df -Pk "$HOME" | awk 'NR==2 {print int($4 / 1024)}')
    [ "$free" -gt 3000 ] || die "only $free MB free in your home folder; this needs about 3000."

    say "Nebula Shell for $(id -un) on $(uname -n)"
    echo "   Replaces your kitty, zsh, Rofi and other listed settings; what you have now is kept and can be put back."
    if [ -n "$TTY" ]; then
        read -rp "   Go on? [Y/n] " a <"$IN" || a=n
        case "$a" in [Nn]*) die "nothing was changed." ;; esac
    fi

    mkdir -p "${XDG_CACHE_HOME:-$HOME/.cache}"   # (not /tmp: that's memory, and this is big)
    tmp=$(mktemp -d "${XDG_CACHE_HOME:-$HOME/.cache}/bedrock-dotfiles.XXXXXX" 2>/dev/null || mktemp -d)
    # shellcheck disable=SC2064
    trap "rm -rf '$tmp'" EXIT
    say "Downloading the desktop (70 MB)"
    curl -fL# --retry 3 -o "$tmp/main.tar.zst" "$BASE/bedrock-dotfiles.tar.zst" || die "couldn't download it from $BASE"
    echo "386c52f7229eaec57c9228c1c588d1612567e15d7d32d8cb90e9c639b0a4c8dd  $tmp/main.tar.zst" | sha256sum -c --quiet || die "the download is damaged. Run it again."


    [ -z "$pkgs" ] || packages
    command -v zstd >/dev/null && command -v python3 >/dev/null || die "zstd and python are needed."
    mkdir "$tmp/p"
    tar --zstd -xf "$tmp/main.tar.zst" -C "$tmp/p"

    # before anything of yours is touched: do its programs run here?
    for a in bedrock monolith-bar strata; do
        ldd "$tmp/p/home/.local/bin/$a" 2>&1 | grep -E 'not found' && die "$a can't run with this system's libraries. Update the system (sudo pacman -Syu) and run this again."
    done
    for a in bin/live-wallpaper share/logout-animation/logout share/nebula-arrive/arrive share/nebula-game/veil; do
        ldd "$tmp/p/home/.local/$a" 2>&1 | grep -E 'not found' && warn "${a##*/} can't run with this system's libraries; the desktop works without it."
    done
    "$tmp/p/home/.local/bin/bedrock" --version >/dev/null 2>&1 || die "Bedrock doesn't start on this computer."

    say "Settings"
    mkdir -p "$STATE"
    # (Monolith's own collection, from its own place; pictures you have already stay as they are)
    mkdir -p "$HOME/Pictures/Wallpapers"
    if [ -n "$walls" ]; then
        echo "   Wallpapers (213 MB, from github.com/apolloKapa/wallpapers)"
        curl -fL# --retry 3 -o "$tmp/walls.tar.gz" "https://codeload.github.com/apolloKapa/wallpapers/tar.gz/1444e3c2e6f2ba701d019354c2bcc61035d9ff3e" \
            && tar --skip-old-files --strip-components=2 --wildcards -xzf "$tmp/walls.tar.gz" -C "$HOME/Pictures/Wallpapers" '*/images/*' || { walls=; warn "The wallpapers didn't download; run this again for them."; }
        rm -f "$tmp/walls.tar.gz"
    fi
    if [ ! -e "$HOME/Pictures/Wallpapers/3840x2160-minimal-monochrome-desktop-wallpapers-v0-9orn3xt37xje1.jpg" ]; then
        curl -fsSL --retry 3 -o "$tmp/first" "https://raw.githubusercontent.com/apolloKapa/wallpapers/1444e3c2e6f2ba701d019354c2bcc61035d9ff3e/images/3840x2160-minimal-monochrome-desktop-wallpapers-v0-9orn3xt37xje1.jpg" \
            && mv "$tmp/first" "$HOME/Pictures/Wallpapers/3840x2160-minimal-monochrome-desktop-wallpapers-v0-9orn3xt37xje1.jpg" || warn "No wallpaper yet: pick one in Settings."
    fi
    python3 -I "$tmp/p/setup.py" "$tmp/p" || die "the settings weren't all put in place. To go back: python3 $STATE/setup.py --undo"

    say "Login screen and lock screen"
    root_file "$tmp/p/root/usr/local/bin/monolith-start-bedrock" /usr/local/bin/monolith-start-bedrock 755
    root_file "$tmp/p/root/usr/share/wayland-sessions/bedrock.desktop" /usr/share/wayland-sessions/bedrock.desktop 644
    root_file "$tmp/p/root/etc/pam.d/monolith" /etc/pam.d/monolith 644
    echo "   Bedrock is on the login screen"

    say "Done"
    echo "   Restart (the system was updated), then pick Bedrock on the login screen, or run start-bedrock from a text console."
    echo "   Super+Space: app launcher    Super+Return: terminal    Super+B: LibreWolf    Super+W: wallpaper    Super+Q: close"
    echo "   Super+N: Nebula Shell, the settings    Super+Esc: power menu    Super+G: game mode    Super+L: lock"
    echo "   Optional: Nebula's login screen, see the README"
    pacman -T lavat >/dev/null || echo "   Optional, from the AUR: paru -S lavat   (the lava lamp; it's themed already)"
    echo "   To go back: python3 ~/.local/share/bedrock-dotfiles/setup.py --undo"
}

main "$@"

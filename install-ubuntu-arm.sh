#!/usr/bin/env bash
# Bedrock desktop, as on the PC: Bedrock + Monolith, live colours, Rofi, kitty, LibreWolf.
# For Ubuntu 26.04 and newer on 64-bit ARM (Raspberry Pi 4 and 5, ARM laptops).   curl -fsSL https://raw.githubusercontent.com/justsomespedfr-netizen/Nebula-Shell/main/install-ubuntu-arm.sh | bash
#   ... | bash -s -- --no-wallpapers    with one wallpaper, not Monolith's whole collection (213 MB)
#   ... | bash -s -- --no-packages      the files only
#   ... | bash -s -- --no-librewolf     without LibreWolf, which comes from its makers' own package source
# Undo:  python3 ~/.local/share/bedrock-dotfiles/setup.py --undo
set -euo pipefail

BASE="${BEDROCK_DOTS_URL:-https://github.com/justsomespedfr-netizen/Nebula-Shell/releases/download/v10}"

NEEDED=(
    # Bedrock, Monolith and what they call
    libseat1 libinput10 libdisplay-info3 libgbm1 libegl1 libgles2 libgl1-mesa-dri libvulkan1 mesa-vulkan-drivers libpixman-1-0 libxkbcommon0 xkb-data xwayland liblua5.4-0
    dbus-user-session xdg-desktop-portal xdg-desktop-portal-wlr xdg-desktop-portal-gtk xdg-utils xdg-terminal-exec gnome-keyring libpam-gnome-keyring
    python3 python3-gi python3-pil python3-websockets python3-jeepney jq curl wget unzip zstd socat bc file git psmisc procps inotify-tools
    imagemagick ffmpeg mpv libmpv2 cava zbar-tools tesseract-ocr tesseract-ocr-eng
    pipewire pipewire-pulse pipewire-alsa wireplumber pulseaudio-utils pavucontrol pamixer playerctl alsa-utils easyeffects
    bluez network-manager iw brightnessctl ddcutil acpi upower lm-sensors libnotify-bin zenity libgtk-3-bin libglib2.0-bin desktop-file-utils
    polkitd pkexec hyprpolkitagent xdg-user-dirs   # the password prompt's stand-in
    libgtk-4-1 libgtk4-layer-shell0 libepoxy0 pciutils   # Nebula's animations and its panel
    # what the launcher, panel, picker and lock screen are drawn with
    qml6-module-qtquick qml6-module-qtquick-window qml6-module-qtquick-layouts qml6-module-qtquick-controls qml6-module-qtquick-templates qml6-module-qtquick-effects
    qml6-module-qtquick-shapes qml6-module-qtqml-workerscript qml6-module-qtqml-models libqt6svg6 libqt6network6 libqt6dbus6 libqt6widgets6 libqt6waylandclient6 libqt6quick6 libjemalloc2 libopengl0 qt6-svg-plugins qt6-image-formats-plugins qt6-wayland
    wl-clipboard cliphist grim slurp swappy wf-recorder swaylock wlsunset wmctrl
    qt5ct qt6ct qtwayland5 adwaita-icon-theme papirus-icon-theme fontconfig
    fonts-jetbrains-mono fonts-noto-core fonts-noto-cjk fonts-noto-color-emoji
    # the terminal and launcher
    kitty rofi zsh zsh-autosuggestions zsh-syntax-highlighting starship fastfetch btop cmatrix
    eza fd-find ripgrep fzf zoxide git-delta gdu neovim nano gcc libc6-dev pkg-config libpango1.0-dev libcairo2-dev
    # the apps files open in
    mousepad loupe zathura zathura-pdf-poppler file-roller
)

say()  { printf '\n\033[1;34m::\033[0m \033[1m%s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m   %s\033[0m\n' "$*"; }
die()  { printf '\n\033[1;31mStopped:\033[0m %s\n' "$*" >&2; exit 1; }

apt() { sudo env DEBIAN_FRONTEND=noninteractive NEEDRESTART_SUSPEND=1 apt-get "$@" <"$IN"; }
here() { [ "$(dpkg-query -W -f '${Status}' "$1" 2>/dev/null)" = "install ok installed" ]; }
packages() {
    local ask=() p have=() gone=() failed=()
    # (one of these does the power profiles already; installing another would clash with it)
    here tuned-ppd || here tlp || NEEDED+=(power-profiles-daemon)
    [ -n "$TTY" ] || ask=(-y)
    say "Packages"
    apt update || die "apt couldn't refresh its package lists. Nothing of yours was changed."
    # (26.04 has no Quickshell; where Ubuntu does, its own fits its Qt)
    if [ -n "$(apt-cache policy quickshell 2>/dev/null | grep 'Candidate: [0-9]')" ]; then NEEDED+=(quickshell); fi
    for p in "${NEEDED[@]}"; do
        if [ -n "$(apt-cache policy "$p" 2>/dev/null | grep 'Candidate: [0-9]')" ]; then have+=("$p"); else gone+=("$p"); fi
    done
    [ ${#gone[@]} -eq 0 ] || warn "Not in this system's repositories, left out: ${gone[*]}"
    if ! apt install --no-install-recommends "${ask[@]}" "${have[@]}"; then
        warn "That didn't work in one go: one at a time."
        for p in "${have[@]}"; do here "$p" || apt install -y --no-install-recommends "$p" || failed+=("$p"); done
        [ ${#failed[@]} -eq 0 ] || warn "Couldn't install: ${failed[*]}"
    fi
    [ -z "$wolf" ] || command -v librewolf >/dev/null || add_librewolf
}
add_librewolf() {
    local a=y
    say "LibreWolf, the browser"
    echo "   Ubuntu doesn't have it. Its makers' package source is added with extrepo, Debian's tool for that."
    if [ -n "$TTY" ]; then read -rp "   Add it? [Y/n] " a <"$IN" || a=n; fi
    case "$a" in [Nn]*) return 0 ;; esac
    apt install -y --no-install-recommends extrepo && sudo extrepo enable librewolf <"$IN" && apt update && apt install -y --no-install-recommends librewolf \
        || warn "LibreWolf couldn't be installed; the rest works without it, with the browser you have."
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
    local wolf=1 v
    for a in "$@"; do
        case "$a" in
            --no-wallpapers) walls= ;;
            --no-packages) pkgs= ;;
            --no-librewolf) wolf= ;;
            *) die "unknown option: $a" ;;
        esac
    done
    [ "$(id -u)" != 0 ] || die "run this as yourself, not root. It asks for your password when it needs it."
    command -v apt-get >/dev/null || die "this is for Ubuntu. For Arch-based systems there's install.sh."
    v=$(ldd --version | sed -n '1s/.* //p')
    dpkg --compare-versions "$v" ge 2.43 || die "this needs Ubuntu 26.04 or newer. This is $(. /etc/os-release; echo "${PRETTY_NAME:-something older}"), and its libraries are too old for Bedrock."
    [ "$(uname -m)" = aarch64 ] && [ "$(dpkg --print-architecture)" = arm64 ] || die "this one is for 64-bit ARM computers. For others there's install-ubuntu.sh."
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

    echo "   Its programs for ARM, and what Ubuntu doesn't have (45 MB)"
    curl -fL# --retry 3 -o "$tmp/ubuntu.tar.zst" "$BASE/ubuntu-arm.tar.zst" || die "couldn't download it from $BASE"
    echo "afb55a1b5fd07ccd5636657d4c33660b8ff8e70bba6d1987386c78b56774c365  $tmp/ubuntu.tar.zst" | sha256sum -c --quiet || die "the download is damaged. Run it again."

    [ -z "$pkgs" ] || packages
    command -v zstd >/dev/null && command -v python3 >/dev/null || die "zstd and python are needed."
    mkdir "$tmp/p"
    tar --zstd -xf "$tmp/main.tar.zst" -C "$tmp/p"
    tar --zstd -xf "$tmp/ubuntu.tar.zst" -C "$tmp/p"
    [ ! -x /usr/bin/quickshell ] || rm -f "$tmp/p/home/.local/bin/quickshell" "$tmp/p/home/.local/bin/qs"
    # (an option Ubuntu's kitty may be too old for)
    dpkg --compare-versions "$(kitty --version 2>/dev/null | awk '{print $2}')" ge 0.51 || sed -i 's/^map --allow-fallback=[a-z,]* /map /' "$tmp/p/home/.config/kitty/kitty.conf"
    printf '@include common-auth\n@include common-account\n' > "$tmp/p/root/etc/pam.d/monolith"

    # before anything of yours is touched: do its programs run here?
    for a in bedrock monolith-bar strata; do
        ldd "$tmp/p/home/.local/bin/$a" 2>&1 | grep -E 'not found' && die "$a can't run with this system's libraries. Update the system (sudo apt update && sudo apt upgrade) and run this again."
    done
    for a in bin/live-wallpaper share/logout-animation/logout share/nebula-arrive/arrive share/nebula-game/veil; do
        ldd "$tmp/p/home/.local/$a" 2>&1 | grep -E 'not found' && warn "${a##*/} can't run with this system's libraries; the desktop works without it."
    done
    PATH="$tmp/p/home/.local/bin:$PATH" quickshell --version >/dev/null 2>&1 || die "Quickshell, which draws the panel and the launcher, doesn't start on this computer. Nothing of yours was changed. $(PATH="$tmp/p/home/.local/bin:$PATH" quickshell --version 2>&1 | tail -n 1)"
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
    echo "   Log out, pick Bedrock with the cogwheel on the login screen, and log in. Or run start-bedrock from a text console."
    echo "   Super+Space: app launcher    Super+Return: terminal    Super+B: LibreWolf    Super+W: wallpaper    Super+Q: close"
    echo "   Super+N: Nebula Shell, the settings    Super+Esc: power menu    Super+G: game mode    Super+L: lock"
    echo "   To go back: python3 ~/.local/share/bedrock-dotfiles/setup.py --undo"
}

main "$@"

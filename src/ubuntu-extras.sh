#!/bin/bash
# What Nebula Shell needs and Ubuntu 26.04 doesn't have, built there: ubuntu-extras.sh OUT.tar.zst
# ubuntu-extras.sh OUT.tar.zst arm64 DESKTOP     the same for ARM, compiled on an ordinary PC, and with it every program of the desktop that
#   isn't a script: Bedrock, the bar and Strata from Monolith's source and patches/, the rest from the source in DESKTOP (bedrock-dotfiles.tar.zst
#   unpacked) and src/fetch. It needs crossbuild-essential-arm64, libstd-rust-dev:arm64, cargo-1.97, libstd-rust-1.97-dev:arm64, and the -dev packages here for arm64 too, with
#   libseat libudev libinput libpixman-1 libxkbcommon libgtk-4 libgtk4-layer-shell libepoxy libmpv libsystemd libpango1.0 libncurses libgles added.
# Run it on Ubuntu 26.04 (a container will do), as root or with these installed:
#   ca-certificates git build-essential cmake ninja-build pkg-config spirv-tools qt6-base-dev qt6-base-private-dev qt6-declarative-dev
#   qt6-declarative-private-dev qt6-shadertools-dev qt6-wayland-dev qt6-wayland-private-dev qt6-svg-dev libcli11-dev libwayland-dev
#   wayland-protocols libdrm-dev libgbm-dev libegl-dev libjemalloc-dev libpipewire-0.3-dev libpam0g-dev libpolkit-agent-1-dev libglib2.0-dev
#   libxcb1-dev libvulkan-dev cargo rustc liblz4-dev zstd
# Two at a time (JOBS: threads each). Every source is checked against the sum here.
set -euo pipefail
out=$(realpath "$1"); arch=${2:-amd64}; here=$(dirname "$(realpath "$0")"); W=${W:-/var/tmp/nebula-extras-$arch}; J=${JOBS:-4}; P=$W/p/home/.local
mkdir -p "$W/src" "$P/bin" "$P/share/fonts/nebula" "$P/share/themes" "$P/share/licenses/nebula-extras"; cd "$W/src"
SOURCES='adw a81780fadfc432be0fc3d89c4ebb41aa28e4f032d42c36f9789c57dd10cfa41c https://github.com/lassekongo83/adw-gtk3/releases/download/v6.5/adw-gtk3v6.5.tar.xz
awww 97b3f1c6d65d9d30e51b17092a45244f8c8549607c9207f3c98d82b28ba18fca https://codeberg.org/LGFae/awww/archive/v0.12.1.tar.gz
jetbrains ef552a3e638f25125c6ad4c51176a6adcdce295ab1d2ffacf0db060caf8c1582 https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/JetBrainsMono.tar.xz
matugen 82044ab8ac3e793b2b94f8f75917b348b4038585133a77c07f5de59c88d65244 https://github.com/InioX/matugen/archive/refs/tags/v4.2.0.tar.gz
quickshell 946a27e2a276917a03c1079e5c60971af84ece73088c3661dee455d92eb420f7 https://github.com/quickshell-mirror/quickshell/archive/refs/tags/v0.3.2.tar.gz
symbols 7e74e36533ccee12c2b81e75bfcf3ccf123d3bb7e7e46d65d94445f23db0c97c https://raw.githubusercontent.com/google/material-design-icons/10ecc14790612ca8fd164e3f4ffe9c16fc50d5b7/variablefont/MaterialSymbolsRounded%5BFILL,GRAD,opsz,wght%5D.ttf'
while read -r name sum url; do
    [ -d "$name" ] && continue
    curl -fsSL --retry 3 -o "$name.src" "$url"; echo "$sum  $name.src" | sha256sum -c --quiet
    mkdir "$name"; case "$url" in *.tar.xz) tar xJf "$name.src" -C "$name" ;; *.ttf) cp "$name.src" "$name/font.ttf" ;; *) tar xzf "$name.src" --strip-components=1 -C "$name" ;; esac
done <<<"$SOURCES"
STRIP=strip; cross=(); rel=release
if [ "$arch" = arm64 ]; then
    T=aarch64-linux-gnu; export CC=$T-gcc CXX=$T-g++ AR=$T-ar PKG_CONFIG=$T-pkg-config STRIP=$T-strip PKG_CONFIG_ALLOW_CROSS=1
    export CARGO_BUILD_TARGET=aarch64-unknown-linux-gnu CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_LINKER=$CC HOST_CC=gcc
    export JEMALLOC_SYS_WITH_LG_PAGE=16   # (some ARM kernels have 16 or 64 KB pages)
    rel=aarch64-unknown-linux-gnu/release
    cross=(-DCMAKE_SYSTEM_NAME=Linux -DCMAKE_SYSTEM_PROCESSOR=aarch64 -DCMAKE_LIBRARY_ARCHITECTURE=$T -DCMAKE_C_COMPILER=$CC -DCMAKE_CXX_COMPILER=$CXX
        -DPKG_CONFIG_EXECUTABLE=/usr/bin/$PKG_CONFIG -DQT_HOST_PATH=/usr -DQT_HOST_PATH_CMAKE_DIR=/usr/lib/x86_64-linux-gnu/cmake -DCMAKE_FIND_ROOT_PATH_MODE_PROGRAM=NEVER)
fi
put() { install -Dm755 "$1" "$P/bin/${1##*/}"; "$STRIP" "$P/bin/${1##*/}"; }
licence() { cp "$1" "$P/share/licenses/nebula-extras/$2"; }
qs() {
    cmake -S quickshell -B quickshell/build -GNinja -DCMAKE_BUILD_TYPE=Release -DDISTRIBUTOR="Nebula Shell" -DDISTRIBUTOR_DEBUGINFO_AVAILABLE=NO \
        -DCRASH_HANDLER=OFF -DX11=OFF -DI3=OFF -DHYPRLAND=OFF -DINSTALL_QML_PREFIX=lib/qt6/qml "${cross[@]}" >quickshell.log 2>&1
    cmake --build quickshell/build -j "$J" >>quickshell.log 2>&1; put quickshell/build/src/quickshell; ln -sf quickshell "$P/bin/qs"; licence quickshell/LICENSE quickshell
}
rust() {   # NAME PROGRAM...
    local n=$1 b; shift; (cd "$n" && cargo build --release --locked -j "$J") >"$n.log" 2>&1
    for b in "$@"; do put "$n/target/$rel/$b"; done; licence "$n/LICENSE" "$n"
}
(set -e; trap '[ $? = 0 ] || tail -30 quickshell.log' EXIT; qs) & a=$!
(set -e; trap '[ $? = 0 ] || tail -n 20 awww.log matugen.log' EXIT; rust awww awww awww-daemon; rust matugen matugen) & b=$!
wait $a; wait $b
if [ "$arch" = arm64 ]; then
    D=$(realpath "$3")/home/.local/share; S=$P/share
    [ -d monolith ] || { git clone -q --depth 1 --branch v8.1.0 https://github.com/apolloKapa/monolith monolith.new; (cd monolith.new
        for p in translucent theme-borders modes-and-live-blur settings-catalogue window-size-and-side focus-next-on-close hover-centers input-retry ask-size-again real-blur \
            input-revoked frame-timing unplug zoom-blur canvas-pan no-notifications-no-lock no-launcher-no-alttab files-window-size files-7z-progress match-screen-heights nebula-effects
        do git apply "$here/../patches/$p.patch"; done); mv monolith.new monolith; }
    native() {   # FOLDER PROGRAM
        (cd "monolith/monolith/native/$1" && "${CARGO:-cargo}" build --release --locked -j "$J") >"$1.log" 2>&1 || { tail -n 30 "$1.log"; return 1; }
        put "monolith/monolith/native/$1/target/$rel/$2"
    }
    native bedrock bedrock & a=$!
    # (these need Rust 1.95; Ubuntu's own is 1.93, with newer ones beside it)
    export CARGO=cargo-1.97 RUSTC=rustc-1.97
    (native bar monolith-bar && native strata strata) & b=$!
    wait $a; wait $b
    c() { local o=$1 pc=$2; shift 2; mkdir -p "$(dirname "$o")"; $CC -O2 -o "$o" "$@" $([ -z "$pc" ] || $PKG_CONFIG --cflags --libs $pc) -lm; "$STRIP" "$o"; }
    gtk='gtk4 gtk4-layer-shell-0 epoxy gio-unix-2.0'; so='-shared -fPIC'
    c "$S/logout-animation/logout" "$gtk" "$D/logout-animation/logout.c"
    c "$S/nebula-arrive/arrive" "$gtk" "$D/nebula-arrive/arrive.c"
    c "$S/nebula-game/veil" "$gtk" "$D/nebula-game/veil.c"
    c "$P/bin/live-wallpaper" 'mpv wayland-client wayland-egl egl glesv2' "$D"/live-wallpaper/{live-wallpaper,layer,xdg}.c
    c "$P/bin/theme-live-portal" libsystemd "$D/theme-live/portal.c"
    c "$S/rofi-glass/glass.so" pangocairo $so -O3 "$D"/rofi-glass/{glass,effect}.c -ldl
    c "$S/cmatrix-theme/theme.so" '' $so "$D/cmatrix-theme/theme.c" -lncursesw -ltinfo
    c "$S/lavat-theme/theme.so" '' $so "$D/lavat-theme/theme.c"
    c "$P/bin/fetch" '' -DFETCH_VERSION="\"$(cat "$here/fetch/VERSION")\"" -DFETCH_CODENAME='"Overclocked ASCII"' -DFETCH_ARCH='"aarch64"' -DFETCH_OS='"Linux"' "$here/fetch/fetch.c"
    (cd "$D" && find . -name '*.qsb' -exec cp --parents {} "$S/" \;)
    find "$S" -name '*.qsb' -exec bash "$here/older-gl.sh" /usr/lib/qt6/bin/qsb {} +      # (for a Raspberry Pi)
    # nothing left behind for the wrong kind of computer
    (cd "$3/home/.local" && find . -type f -exec sh -c 'for f; do [ "$(head -c4 "$f" | tail -c3)" = ELF ] && [ ! -f "$0/$f" ] && echo "not built: $f"; done; :' "$P" {} +) | tee missing.txt; [ ! -s missing.txt ]
fi
cp -r adw/adw-gtk3 adw/adw-gtk3-dark "$P/share/themes/"
cp jetbrains/JetBrainsMonoNerdFont-{Regular,Bold,Italic,BoldItalic}.ttf "$P/share/fonts/nebula/"; licence jetbrains/OFL.txt jetbrains-mono-nerd
cp symbols/font.ttf "$P/share/fonts/nebula/MaterialSymbolsRounded.ttf"
ln -sf /usr/bin/fdfind "$P/bin/fd"   # (Ubuntu's name for it)
tar --zstd --owner=0 --group=0 --numeric-owner -cf "$out" -C "$W/p" home; ls -la "$P/bin" "$out"

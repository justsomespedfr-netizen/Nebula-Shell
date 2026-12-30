#!/bin/bash
# What Nebula Shell needs and Ubuntu 26.04 doesn't have, built there: ubuntu-extras.sh OUT.tar.zst
# Run it on Ubuntu 26.04 (a container will do), as root or with these installed:
#   ca-certificates git build-essential cmake ninja-build pkg-config spirv-tools qt6-base-dev qt6-base-private-dev qt6-declarative-dev
#   qt6-declarative-private-dev qt6-shadertools-dev qt6-wayland-dev qt6-wayland-private-dev qt6-svg-dev libcli11-dev libwayland-dev
#   wayland-protocols libdrm-dev libgbm-dev libegl-dev libjemalloc-dev libpipewire-0.3-dev libpam0g-dev libpolkit-agent-1-dev libglib2.0-dev
#   libxcb1-dev libvulkan-dev cargo rustc liblz4-dev zstd
# Two at a time (JOBS: threads each). Every source is checked against the sum here.
set -euo pipefail
out=$(realpath "$1"); W=${W:-/var/tmp/nebula-extras}; J=${JOBS:-4}; P=$W/p/home/.local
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
put() { install -Dm755 -s "$1" "$P/bin/${1##*/}"; }
licence() { cp "$1" "$P/share/licenses/nebula-extras/$2"; }
qs() {
    cmake -S quickshell -B quickshell/build -GNinja -DCMAKE_BUILD_TYPE=Release -DDISTRIBUTOR="Nebula Shell" -DDISTRIBUTOR_DEBUGINFO_AVAILABLE=NO \
        -DCRASH_HANDLER=OFF -DX11=OFF -DI3=OFF -DHYPRLAND=OFF -DINSTALL_QML_PREFIX=lib/qt6/qml >quickshell.log 2>&1
    cmake --build quickshell/build -j "$J" >>quickshell.log 2>&1; put quickshell/build/src/quickshell; ln -sf quickshell "$P/bin/qs"; licence quickshell/LICENSE quickshell
}
rust() {   # NAME PROGRAM...
    local n=$1 b; shift; (cd "$n" && cargo build --release --locked -j "$J") >"$n.log" 2>&1
    for b in "$@"; do put "$n/target/release/$b"; done; licence "$n/LICENSE" "$n"
}
(set -e; trap '[ $? = 0 ] || tail -30 quickshell.log' EXIT; qs) & a=$!
(set -e; trap '[ $? = 0 ] || tail -n 20 awww.log matugen.log' EXIT; rust awww awww awww-daemon; rust matugen matugen) & b=$!
wait $a; wait $b
cp -r adw/adw-gtk3 adw/adw-gtk3-dark "$P/share/themes/"
cp jetbrains/JetBrainsMonoNerdFont-{Regular,Bold,Italic,BoldItalic}.ttf "$P/share/fonts/nebula/"; licence jetbrains/OFL.txt jetbrains-mono-nerd
cp symbols/font.ttf "$P/share/fonts/nebula/MaterialSymbolsRounded.ttf"
ln -sf /usr/bin/fdfind "$P/bin/fd"   # (Ubuntu's name for it)
tar --zstd --owner=0 --group=0 --numeric-owner -cf "$out" -C "$W/p" home; ls -la "$P/bin" "$out"

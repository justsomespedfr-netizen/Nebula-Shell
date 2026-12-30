#!/bin/bash
# older-gl.sh QSB FILE.qsb...   adds a copy for OpenGL 3.1 (GLSL 1.40), the newest a Raspberry Pi has, to Qt's shader files.
set -e
qsb=$1; shift; t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
for f; do
    "$qsb" -x glsl,330 -o "$t/a" "$f" >/dev/null
    sed 's/^#version 330.*/#version 140/; s/^layout(location = [0-9]*) \(in\|out\) /\1 /' "$t/a" >"$t/b"
    "$qsb" -r "glsl,140,$t/b" "$f" >/dev/null
    "$qsb" -d "$f" | grep -q 'GLSL 140' || { echo "$f: not added"; exit 1; }
done

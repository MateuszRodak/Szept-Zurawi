#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
if [[ $(uname -sm) != "Linux x86_64" ]]; then
    echo "Setup requires Linux x86_64" >&2
    exit 1
fi
for tool in git curl sha256sum tar xz unzip python3 ss zstd; do
    command -v "$tool" >/dev/null || { echo "Missing $tool – see README.md" >&2; exit 1; }
done
mkdir -p .local logs builds blender/previews
cd .local
fetch(){
 if ! echo "$2  ${1##*/}" | sha256sum --status -c -; then
 curl -fLsS --retry 3 "$1" -o "${1##*/}.part"
 echo "$2  ${1##*/}.part" | sha256sum -c -
 mv "${1##*/}.part" "${1##*/}"
 fi
}
g=Godot_v4.8-stable_linux.x86_64
b=blender-4.5.18-linux-x64
fetch https://github.com/godotengine/godot/releases/download/4.8-stable/$g.zip df6cc1aa1dab73ae61bfe9607a4cbcd8e9d8312f1c2792bc7234c2c3bb3b8893
unzip -oq "$g.zip"
ln -sfn "$g" godot
./godot --version
fetch https://download.blender.org/release/Blender4.5/$b.tar.xz 1109ac2261edee8d1074283ddefc6f150a7590e1d6c73ac00144ce64cc81ffad
test -x "$b/blender" || tar xf "$b.tar.xz"
ln -sfn "$b/blender" blender
./blender --version | sed -n "1p"

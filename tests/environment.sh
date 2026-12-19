#!/bin/bash
# Isolated fixture. Never download or run the real engines.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
mkdir "$tmp/tools" "$tmp/bin"
cp bootstrap.sh setup.sh "$tmp"
cp tools/environment.py "$tmp/tools"
cd "$tmp"
unset SZEPT_GODOT SZEPT_BLENDER
export PATH="$tmp/bin:/usr/bin:/bin"
mock() {
    printf '#!/bin/sh\necho "%s"\n' "$2" >"bin/$1"
    chmod +x "bin/$1"
}
reject() {
    if "$@" >result 2>&1; then echo "Unexpected success $*"; exit 1; fi
}
mock godot 4.8.stable.official.test
mock blender 'Blender 4.5.18 LTS'
./bootstrap.sh --check --offline
test ! -e .local
./setup.sh --play --offline
test ! -e .local/blender
test "$(readlink .local/godot)" = "$tmp/bin/godot"
./setup.sh --dev --offline
test ! -e .local/blender
./setup.sh --full --offline
test "$(readlink .local/blender)" = "$tmp/bin/blender"
mock 'custom engine' 4.8.stable.official.test
SZEPT_GODOT="$tmp/bin/custom engine" ./setup.sh --offline
test "$(readlink .local/godot)" = "$tmp/bin/custom engine"
SZEPT_GODOT="$tmp/.local/godot" ./setup.sh --offline
test -x .local/godot
mock 'custom engine' 4.9.stable.official.test
reject env SZEPT_GODOT="$tmp/bin/custom engine" ./setup.sh --offline
grep -q SZEPT_GODOT result
./setup.sh --offline
test "$(readlink .local/godot)" = "$tmp/bin/godot"
unlink .local/blender
echo keep >.local/blender
reject ./setup.sh --offline
grep -q Chroniony result
test "$(cat .local/blender)" = keep
echo 'PASS modes, versions, overrides and file protection'

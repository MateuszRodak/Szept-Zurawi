#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p builds logs
./import.sh
.local/godot --headless --path game --export-pack Linux ../builds/Szept.pck 2>&1 | tee logs/pack
if grep ERROR logs/pack; then exit 1; fi
test -s builds/Szept.pck

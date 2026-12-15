#!/bin/bash
set -eu
cd "$(dirname "$0")"
mkdir -p game/assets/faces
.local/blender -b --factory-startup --python-exit-code 1 -P blender/scripts/portraits.py
./import.sh

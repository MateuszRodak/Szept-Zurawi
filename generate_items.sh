#!/bin/bash
set -eu
cd "$(dirname "$0")"
mkdir -p game/assets/items blender/models/items
.local/blender -b --factory-startup --python-exit-code 1 -P blender/scripts/items.py
./import.sh

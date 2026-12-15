#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p blender/{models,previews} game/assets
.local/blender -b --factory-startup --python-exit-code 1 -P blender/scripts/forge.py
./generate_couriers.sh
./generate_portraits.sh
./generate_landmarks.sh
./generate_living.sh
./generate_hud.sh

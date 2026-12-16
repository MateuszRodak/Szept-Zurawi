#!/bin/bash
set -eu
cd "$(dirname "$0")"
.local/blender -b --factory-startup --python-exit-code 1 -P blender/scripts/bestiary.py
.local/blender -b --factory-startup --python-exit-code 1 -P blender/scripts/bear.py
./import.sh

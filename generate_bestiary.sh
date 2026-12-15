#!/bin/bash
set -eu
cd "$(dirname "$0")"
.local/blender -b --factory-startup --python-exit-code 1 -P blender/scripts/bestiary.py
./import.sh

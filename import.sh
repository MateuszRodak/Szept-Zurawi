#!/bin/bash
set -eu
cd "$(dirname "$0")"
.local/godot --headless --path game --import

#!/bin/bash
set -eu
cd "$(dirname "$0")"
exec .local/godot --headless --path game -- --server "$@"

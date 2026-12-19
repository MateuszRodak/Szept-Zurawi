#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
if ! command -v python3 >/dev/null || ! python3 -I -B -c 'import sys; sys.exit(sys.version_info < (3,9))'; then
    echo 'Wymagany Python 3.9+ (pakiet python3).' >&2
    exit 1
fi
exec python3 -I -B tools/environment.py "$@"

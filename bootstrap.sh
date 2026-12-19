#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
./setup.sh "$@"
for option in "$@"; do
    case "$option" in
        --check|--clean-cache|-h|--help) exit 0 ;;
    esac
done
if [[ " $* " != *" --play "* ]]; then
    python3 -I -B tools/verify_assets.py
fi
./import.sh 2>&1 | tee logs/import.log
if grep -Eq 'SCRIPT ERROR|ERROR:' logs/import.log; then
    exit 1
fi
echo 'Gotowe. Uruchom ./play.sh'

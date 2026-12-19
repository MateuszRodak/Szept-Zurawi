#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
./setup.sh
python3 tools/verify_assets.py
./import.sh 2>&1 | tee logs/import.log
if grep -Eq 'SCRIPT ERROR|ERROR:' logs/import.log; then
    exit 1
fi
echo 'Gotowe. Uruchom ./play.sh'

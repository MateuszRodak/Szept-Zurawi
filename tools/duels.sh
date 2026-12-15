#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
.local/godot --headless --path game -s scripts/check_duels.gd 2>&1 | tee logs/duels
if grep ERROR logs/duels; then exit 1; fi
for kind in goblin guardian; do
    ./run_server.sh --probe "--$kind" > "logs/$kind-server" 2>&1 &
    pid=$!
    trap 'kill "$pid" 2>/dev/null || true' EXIT
    for i in {1..120}; do grep -q READY "logs/$kind-server" && break; sleep .1; done
    grep READY "logs/$kind-server"
    timeout 50 ./run_client.sh --probe "--$kind" >"logs/$kind-client" 2>&1
    grep TRIAL "logs/$kind-client"
    if grep -E 'ERROR|WARNING' logs/"$kind"-*; then exit 1; fi
    kill "$pid" || true
    wait "$pid" || true
    trap - EXIT
done

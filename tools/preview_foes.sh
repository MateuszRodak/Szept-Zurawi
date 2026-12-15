#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
if (( $# == 0 )); then set -- wolf goblin guardian; fi
for kind in "$@"; do
    case "$kind" in wolf|goblin|guardian) ;; *) exit 2 ;; esac
    ./run_server.sh --probe "--$kind" > "logs/$kind-server" 2>&1 &
    pid=$!
    trap 'kill "$pid" 2>/dev/null || true' EXIT
    for i in {1..120}; do grep -q READY "logs/$kind-server" && break; sleep .1; done
    grep READY "logs/$kind-server"
    timeout 20 ./run_client.sh --probe "--$kind" --preview-foe >"logs/$kind-client" 2>&1
    if grep -E 'ERROR|WARNING' logs/"$kind"-*; then exit 1; fi
    kill "$pid" || true
    wait "$pid" || true
    trap - EXIT
done

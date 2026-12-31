#!/bin/bash
# Test only the probe server. Both processes share a disposable Godot data directory.
set -eu
cd "$(dirname "$0")/.."
export XDG_DATA_HOME
XDG_DATA_HOME=$(mktemp -d)
pid=
stop_server() {
    if [[ -n "$pid" ]]; then
        kill "$pid" 2>/dev/null || true
        wait "$pid" 2>/dev/null || true
        pid=
    fi
}
trap stop_server EXIT
start_server() {
    ./run_server.sh --probe --gallery --resume-test "$@" >"$XDG_DATA_HOME/server" 2>&1 &
    pid=$!
    for i in {1..120}; do grep -q READY "$XDG_DATA_HOME/server" && break; sleep .1; done
    grep -q READY "$XDG_DATA_HOME/server"
}
visit() {
    local status=0
    timeout 22 ./run_client.sh --probe --gallery --resume-test "$@" >"$XDG_DATA_HOME/client" 2>&1 || status=$?
    grep -hE 'PASS|ERROR|WARNING|at: |\[0\]' "$XDG_DATA_HOME"/{server,client} || true
    if grep -qE 'ERROR|WARNING' "$XDG_DATA_HOME"/{server,client}; then return 1; fi
    return "$status"
}
start_server --first-trip
visit --first-trip
grep -q 'PASS confirmed logout' "$XDG_DATA_HOME/client"
stop_server
start_server
visit
for i in {1..120}; do grep -q LEFT "$XDG_DATA_HOME/server" && break; sleep .1; done
grep -q LEFT "$XDG_DATA_HOME/server"
visit --reconnect
grep -q 'PASS confirmed logout' "$XDG_DATA_HOME/client"
echo "PASS autosave, exit, server restart, dropped connection and reconnect"

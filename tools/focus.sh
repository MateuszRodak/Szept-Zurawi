#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
./run_server.sh --probe --gallery --focus-test >logs/focus-server 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
for i in {1..100}; do grep -q READY logs/focus-server && break; sleep .1; done
grep -q READY logs/focus-server
timeout 35 ./run_client.sh --probe --gallery --focus-test >logs/focus-client 2>&1
if grep -E 'ERROR|WARNING' logs/focus-{server,client}; then exit 1; fi
grep PASS logs/focus-client

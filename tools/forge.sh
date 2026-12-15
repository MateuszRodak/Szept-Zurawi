#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
./run_server.sh --probe --gallery --forge-test >logs/forge-server 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
for i in {1..100}; do grep -q READY logs/forge-server && break; sleep .1; done
grep -q READY logs/forge-server
timeout 35 ./run_client.sh --probe --gallery --forge-test >logs/forge-client 2>&1
if grep -E 'ERROR|WARNING' logs/forge-{server,client}; then exit 1; fi
grep PASS logs/forge-client

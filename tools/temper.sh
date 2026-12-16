#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
./run_server.sh --probe --gallery --forge-test --upgrade-test >logs/temper-server 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
for i in {1..100}; do grep -q READY logs/temper-server && break; sleep .1; done
grep -q READY logs/temper-server
timeout 18 ./run_client.sh --probe --gallery --forge-test --upgrade-test >logs/temper-client 2>&1
if grep -E 'ERROR|WARNING' logs/temper-{server,client}; then exit 1; fi
grep PASS logs/temper-client

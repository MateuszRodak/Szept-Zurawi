#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
./run_server.sh --probe --gallery --living "$@" >logs/living-server 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
for i in {1..100}; do grep -q READY logs/living-server && break; sleep .1; done
grep -q READY logs/living-server
timeout 14 ./run_client.sh --probe --gallery --living "$@" >logs/living-client 2>&1
if grep -E 'ERROR|WARNING' logs/living-{server,client}; then exit 1; fi
grep PASS logs/living-client

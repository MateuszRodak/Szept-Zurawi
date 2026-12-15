#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
./run_server.sh --probe --gallery --resources >logs/resources-server 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
for i in {1..100}; do grep -q READY logs/resources-server && break; sleep .1; done
grep -q READY logs/resources-server
timeout 35 ./run_client.sh --probe --gallery --resources >logs/resources-client 2>&1
if grep -E 'ERROR|WARNING' logs/resources-{server,client}; then exit 1; fi
grep PASS logs/resources-client

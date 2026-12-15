#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
./run_server.sh --probe --gallery --intro >logs/intro-server 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
for i in {1..100}; do grep -q READY logs/intro-server && break; sleep .1; done
grep -q READY logs/intro-server
timeout 35 ./run_client.sh --probe --gallery --intro >logs/intro-client 2>&1
if grep -E 'ERROR|WARNING' logs/intro-{server,client}; then exit 1; fi
grep PASS logs/intro-client

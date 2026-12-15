#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
./run_server.sh --probe >logs/js 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
for i in {1..100}; do grep -q READY logs/js && break; sleep .1; done
grep -q READY logs/js
timeout 35 ./run_client.sh --probe --journey >logs/jc 2>&1
if grep -E 'ERROR|WARNING' logs/j{c,s}; then exit 1; fi
grep "PASS journey" logs/jc

#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
./run_server.sh --probe --gallery >logs/gs 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
for i in {1..100}; do grep -q READY logs/gs && break; sleep .1; done
grep -q READY logs/gs
timeout 65 ./run_client.sh --probe --gallery "$@" >logs/gc 2>&1
if grep -E 'ERROR|WARNING' logs/g{c,s}; then exit 1; fi
grep "RETURN home true" logs/gc

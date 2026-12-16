#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
if [ "$#" -eq 0 ]; then set -- --interaction-test; fi
./run_server.sh --probe --gallery "$@" >logs/reaction-server 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
for i in {1..100}; do grep -q READY logs/reaction-server && break; sleep .1; done
grep -q READY logs/reaction-server
timeout 18 ./run_client.sh --probe --gallery "$@" >logs/reaction-client 2>&1
if grep -E 'ERROR|WARNING' logs/reaction-{server,client}; then exit 1; fi
grep PASS logs/reaction-client

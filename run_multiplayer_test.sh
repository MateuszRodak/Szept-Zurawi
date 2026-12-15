#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p logs
./run_server.sh --probe >logs/server 2>&1 &
server=$!
trap 'kill "$server" 2>/dev/null || true' EXIT
for i in {1..100}; do grep -q READY logs/server && break; sleep .1; done
grep READY logs/server
timeout 30 ./run_client.sh --probe >logs/a 2>&1 &
a=$!
timeout 30 ./run_client.sh --probe >logs/b 2>&1 &
b=$!
result=0
wait "$a" || result=1
wait "$b" || result=1
sleep .5
cat logs/{server,a,b}
test "$result" = 0
grep -q PASS logs/a && grep -q PASS logs/b || exit 1
test "$(grep -c LEFT logs/server)" = 2
if grep -E 'ERROR|SCRIPT ERROR' logs/{server,a,b}; then exit 1; fi

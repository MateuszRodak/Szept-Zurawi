#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
scenario=${1:---shared-hp}
[[ "$scenario" == --judgment || "$scenario" == --brake || "$scenario" == --book || "$scenario" == --shared-hp || "$scenario" == --quest-targets || "$scenario" == --patterns ]] || exit 2
./run_server.sh --probe --gallery "$scenario" >logs/shared-server 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
for i in {1..100}; do grep -q READY logs/shared-server && break; sleep .1; done
grep -q READY logs/shared-server
clients=()
for client in a b; do
    if [[ "$client" == b ]]; then
        for i in {1..200}; do grep -q JOIN logs/shared-server && break; sleep .1; done
        grep -q JOIN logs/shared-server
    fi
    options=("$scenario")
    if [[ "$scenario" == --judgment ]]; then
        if [[ "$client" == a ]]; then options+=(--pair); else options=(--watch-judgment); fi
    elif [[ "$scenario" == --brake ]]; then
        if [[ "$client" == a ]]; then options+=(--pair); else options=(--watch-brake); fi
    elif [[ "$scenario" == --book ]]; then
        if [[ "$client" == a ]]; then options+=(--pair); else options=(--watch-book); fi
    elif [[ "$scenario" == --patterns && "$client" == b ]]; then
        options=(--watch-patterns)
    elif [[ "$scenario" == --quest-targets ]]; then
        if [[ "$client" == a ]]; then options+=(--pair); else options+=(--observer); fi
    fi
    XDG_DATA_HOME="$(mktemp -d)" timeout 40 ./run_client.sh --probe --gallery "${options[@]}" >"logs/shared-$client" 2>&1 &
    clients+=("$!")
done
for client in "${clients[@]}"; do wait "$client"; done
if grep -E 'ERROR|WARNING' logs/shared-{server,a,b}; then exit 1; fi
if [[ "$scenario" == --judgment ]]; then
    grep "PASS judgment" logs/shared-a
    grep "PASS observer" logs/shared-b
    exit 0
fi
if [[ "$scenario" == --brake ]]; then
    grep 'PASS skill book' logs/shared-a
    grep 'PASS observer' logs/shared-b
    exit 0
fi
if [[ "$scenario" == --patterns ]]; then
    first=$(grep '^PASS pattern phases ' logs/shared-a)
    second=$(grep '^PASS pattern phases ' logs/shared-b)
    [[ "$first" == "$second" ]]
    grep '^PASS visible warning' logs/shared-a
    grep '^PASS hidden warning' logs/shared-b
    printf '%s\n' "$first"
    exit 0
fi
if [[ "$scenario" == --quest-targets ]]; then
    grep 'PASS local icons' logs/shared-a
    grep 'PASS observer' logs/shared-b
    exit 0
fi
if [[ "$scenario" == --book ]]; then
    grep 'PASS bestiary' logs/shared-a
    grep 'PASS observer' logs/shared-b
    exit 0
fi
grep -h 'PASS shared HP' logs/shared-{a,b} | sort -k6n >logs/shared-result
awk 'NR==1 { hp=$4; low=$6 } END { exit !(NR==2 && low==1 && $6==6 && hp==$4) }' logs/shared-result
cat logs/shared-result

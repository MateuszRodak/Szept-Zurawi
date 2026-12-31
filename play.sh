#!/bin/bash
set -eu
cd "$(dirname "$0")"
if [[ ! -x .local/godot || ! -d game/.godot/imported ]]; then
    echo 'Uruchom najpierw ./bootstrap.sh' >&2
    exit 1
fi
mkdir -p logs
pid=
session=
finish() {
    if [[ -n "$session" ]]; then rmdir "$session" 2>/dev/null || true; fi
    if [[ -n "$pid" ]]; then
        # Give the server time to flush the last grounded positions on exit.
        for i in {1..30}; do
            kill -0 "$pid" 2>/dev/null || break
            sleep .1
        done
        kill "$pid" 2>/dev/null || true
        wait "$pid" 2>/dev/null || true
    fi
}
trap finish EXIT
trap 'exit 130' INT TERM
ready() {
    ss -H -lun 'sport = :31875' | grep -Eq '(^|[[:space:]])(127\.0\.0\.1|\[::ffff:127\.0\.0\.1\]):31875[[:space:]]'
}
if ! ready; then
    session=$(mktemp -d)
    ./run_server.sh --launcher-session "$session" >>logs/play-server.log 2>&1 &
    pid=$!
    for i in {1..200}; do
        kill -0 "$pid" 2>/dev/null || break
        ready && break
        sleep .1
    done
    if ! kill -0 "$pid" 2>/dev/null || ! ready; then
        echo 'Błąd serwera. Sprawdź logs/play-server.log i port UDP 31875.' >&2
        exit 1
    fi
fi
./run_client.sh "$@"

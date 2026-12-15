#!/bin/bash
# Retry a flaky command a fixed number of times, with backoff reported on stderr.

attempts=${RETRY_MAX:-4}
delay=1

state=$(mktemp)
trap 'rm -f "$state"' EXIT
echo 0 > "$state"

flaky() {
    local n
    n=$(< "$state")
    n=$((n + 1))
    echo "$n" > "$state"
    echo "flaky attempt $n" >&2
    if (( n < 3 )); then
        return 75
    fi
    echo "success payload"
    return 0
}

retry() {
    local tries=$1; shift
    local i rc out
    for (( i = 1; i <= tries; i++ )); do
        if out=$("$@"); then
            printf '%s\n' "$out"
            return 0
        fi
        rc=$?
        echo "attempt $i failed rc=$rc" >&2
        if (( i < tries )); then
            echo "sleeping (simulated) ${delay}s" >&2
            delay=$(( delay * 2 ))
        fi
    done
    echo "giving up after $tries attempts" >&2
    return "$rc"
}

retry "$attempts" flaky
status=$?
echo "final status: $status"
echo "state file says: $(cat "$state")"

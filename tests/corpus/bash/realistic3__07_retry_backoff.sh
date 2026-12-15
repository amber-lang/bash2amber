#!/bin/bash
# retry with exponential backoff; sleeps are tiny
attempts=0
flaky() {
    attempts=$((attempts + 1))
    if (( attempts < 3 )); then
        echo "attempt $attempts failed" >&2
        return 1
    fi
    echo "attempt $attempts ok"
    return 0
}
retry() {
    local max=$1; shift
    local delay=0.01 n=0
    until "$@"; do
        n=$((n + 1))
        if (( n >= max )); then
            echo "giving up after $n" >&2
            return 1
        fi
        sleep "$delay"
        delay=$(awk -v d="$delay" 'BEGIN { print d * 2 }')
    done
    echo "succeeded after $n retries"
}
retry 5 flaky
echo "status=$? attempts=$attempts"
attempts=-10
retry 2 flaky 2>&1
echo "status=$?"
never() { return 1; }
retry 3 never
echo "last=$?"

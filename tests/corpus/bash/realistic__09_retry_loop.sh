#!/bin/bash
attempts=0
max=4
attempt_op() {
    attempts=$((attempts + 1))
    if [ "$attempts" -ge 3 ]; then
        return 0
    fi
    echo "attempt $attempts failed" >&2
    return 1
}
until attempt_op; do
    if [ "$attempts" -ge "$max" ]; then
        echo "giving up"
        exit 1
    fi
    sleep 0
done
echo "succeeded after $attempts attempts"
n=0
while true; do
    n=$((n+1))
    [ $n -eq 2 ] && continue
    echo "loop $n"
    [ $n -ge 4 ] && break
done

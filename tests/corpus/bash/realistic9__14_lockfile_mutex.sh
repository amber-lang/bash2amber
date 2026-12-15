#!/bin/bash
# Acquire a lock file with noclobber, run critical section, release via trap.

lockdir=$(mktemp -d)
lockfile="$lockdir/job.lock"

acquire() {
    local owner=$1
    set -o noclobber
    if { echo "$owner" > "$lockfile"; } 2>/dev/null; then
        set +o noclobber
        return 0
    fi
    set +o noclobber
    echo "lock busy, held by $(cat "$lockfile")" >&2
    return 1
}

release() {
    rm -f "$lockfile"
    echo "released"
}

cleanup() {
    release
    rm -rf "$lockdir"
}
trap cleanup EXIT

if acquire "job-A"; then
    echo "job-A got the lock"
else
    echo "job-A could not lock"
fi

if acquire "job-B"; then
    echo "job-B got the lock"
else
    echo "job-B could not lock (status $?)"
fi

[ -f "$lockfile" ] && echo "lock file contains: $(cat "$lockfile")"
release
if acquire "job-C"; then
    echo "job-C got the lock after release"
fi
echo "done"

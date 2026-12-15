#!/bin/bash
# Train timetable query: find the next departures from a station after a given HH:MM
timetable() {
cat <<'T'
EAST 07:10 Central
EAST 08:05 Central
EAST 09:30 Riverside
WEST 07:45 Central
WEST 08:50 Harbor
WEST 10:00 Harbor
EAST 11:15 Central
T
}

to_min() {
    local hh=${1%%:*} mm=${1##*:}
    echo $(( 10#$hh * 60 + 10#$mm ))
}

query() {
    local from=$1 after=$2 limit=${3:-2}
    local after_min found=0
    after_min=$(to_min "$after")
    while read -r dir time dest; do
        if (( $(to_min "$time") >= after_min )) && [[ $dir == "$from" ]]; then
            printf '%s to %-9s at %s\n' "$dir" "$dest" "$time"
            found=$((found + 1))
            (( found >= limit )) && break
        fi
    done < <(timetable)
    if (( found == 0 )); then
        echo "no departures $from after $after"
        return 1
    fi
}

query EAST 08:00
query WEST 08:00 1
query WEST 23:00 || echo "exit status $?"

#!/bin/bash
# Summarize an access log by hour and by status class
set -euo pipefail
log=$(mktemp)
trap 'rm -f "$log"' EXIT
cat >"$log" <<'LOG'
10.0.0.1 - - [12/Mar/2024:08:01:12 +0000] "GET /index.html HTTP/1.1" 200 512
10.0.0.2 - - [12/Mar/2024:08:17:44 +0000] "GET /api/items HTTP/1.1" 500 37
10.0.0.1 - - [12/Mar/2024:09:03:01 +0000] "POST /api/items HTTP/1.1" 201 99
10.0.0.3 - - [12/Mar/2024:09:45:59 +0000] "GET /missing HTTP/1.1" 404 0
10.0.0.2 - - [12/Mar/2024:09:46:00 +0000] "GET /index.html HTTP/1.1" 304 0
10.0.0.4 - - [12/Mar/2024:11:12:00 +0000] "GET /api/items HTTP/1.1" 200 2048
malformed line here
10.0.0.4 - - [12/Mar/2024:11:59:59 +0000] "DELETE /api/items/3 HTTP/1.1" 503 12
LOG

declare -A hits errs
total=0
while read -r ip _ _ stamp _ method path _ status bytes; do
    # stamp looks like [12/Mar/2024:08:01:12
    [[ $stamp =~ :([0-9]{2}): ]] || continue
    hour=${BASH_REMATCH[1]}
    total=$((total + 1))
    hits[$hour]=$(( ${hits[$hour]:-0} + 1 ))
    case "$status" in
        5??|4??) errs[$hour]=$(( ${errs[$hour]:-0} + 1 )) ;;
    esac
done < "$log"

echo "total requests: $total"
for h in $(printf '%s\n' "${!hits[@]}" | sort -n); do
    printf 'hour %s: %2d hits, %d errors\n' "$h" "${hits[$h]}" "${errs[$h]:-0}"
done
busiest=""
max=-1
for h in "${!hits[@]}"; do
    if (( hits[$h] > max )); then max=${hits[$h]}; busiest=$h; fi
done
echo "busiest hour: $busiest ($max)"

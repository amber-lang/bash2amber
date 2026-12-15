#!/bin/bash
set -o pipefail
status_file=$(mktemp)
trap 'rm -f "$status_file"' EXIT
cat > "$status_file" <<'EOF'
api        up      120ms
db         up      15ms
cache      degraded 900ms
worker     down    -
search     up      48ms
mailer     timeout 5000ms
cdn        up      22ms
EOF

declare -A counts
failures=0
report=""
while read -r svc state latency; do
    [[ $svc == \#* ]] && continue
    case "$state" in
        up)       level=OK ;;
        degraded) level=WARN ;;
        down|timeout) level=FAIL ;;
        *)        level=UNKNOWN ;;
    esac
    (( counts[$level]++ ))
    if [[ $level == FAIL ]]; then
        (( failures++ ))
    fi
    ms=${latency%ms}
    if [[ $ms =~ ^[0-9]+$ ]] && (( ms > 500 )); then
        slow=" (slow)"
    else
        slow=""
    fi
    report+=$(printf '%-8s %-10s %s%s' "$svc" "$level" "$latency" "$slow")$'\n'
done < "$status_file"

printf '%s' "$report" | sort -k2,2 | column -t 2>/dev/null || printf '%s' "$report" | sort -k2,2
echo
for level in OK WARN FAIL UNKNOWN; do
    printf '%-8s %d\n' "$level:" "${counts[$level]:-0}"
done

worst=OK
for svc in api db cache worker; do
    grep -q "^$svc " "$status_file" && worst=$(grep "^$svc " "$status_file" | awk '{print $2}')
done
echo "last checked-state of core: $worst"

if (( failures > 0 )); then
    echo "exiting with $failures failure(s)" >&2
fi
exit "$failures"

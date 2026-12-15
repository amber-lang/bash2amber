#!/bin/bash
# Log file analyzer
LOG=$(mktemp)
cat > "$LOG" <<'LOGEOF'
2024-01-01 10:00:01 INFO server started
2024-01-01 10:00:05 DEBUG loading config
2024-01-01 10:01:12 WARN disk usage 85%
2024-01-01 10:02:44 ERROR connection refused
2024-01-01 10:03:00 INFO request ok
2024-01-01 10:03:10 ERROR timeout after 30s
2024-01-01 10:04:00 WARN retry scheduled
LOGEOF

declare -A counts=()
levels="INFO DEBUG WARN ERROR"
for lvl in $levels; do
    counts[$lvl]=$(grep -c " $lvl " "$LOG")
done

echo "=== Report ==="
total=0
for lvl in $levels; do
    echo "$lvl: ${counts[$lvl]}"
    total=$((total + ${counts[$lvl]}))
done
echo "Total lines: $total"

errors=$(awk '$3 == "ERROR" { $1=""; $2=""; $3=""; sub(/^ +/, ""); print }' "$LOG")
if [ -n "$errors" ]; then
    echo "Errors:"
    echo "$errors" | sed 's/^/  - /'
fi
rm -f "$LOG"

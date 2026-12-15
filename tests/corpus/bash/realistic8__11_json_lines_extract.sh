#!/bin/bash
# Extract fields from JSON-lines records with sed/awk (no jq), then aggregate
data=$(mktemp)
trap 'rm -f "$data"' EXIT
cat > "$data" <<'JL'
{"id": 1, "user": "ann", "event": "login", "ms": 120}
{"id": 2, "user": "bob", "event": "upload", "ms": 3400}
{"id": 3, "user": "ann", "event": "logout", "ms": 15}
{"id": 4, "user": "cy", "event": "upload", "ms": 980}
{"id": 5, "user": "bob", "event": "login", "ms": 95}
JL

field() {
    local key=$1
    sed -n -E "s/.*\"$key\": *\"?([^,\"}]*)\"?.*/\1/p"
}

echo "users:"
field user < "$data" | sort | uniq -c | awk '{ printf "  %-5s %s\n", $2, $1 }'

echo "uploads total ms:"
grep '"event": "upload"' "$data" | field ms | awk '{ s += $1 } END { print "  " s }'

echo "slow events (>500ms):"
while IFS= read -r rec; do
    ms=$(printf '%s\n' "$rec" | field ms)
    if [ "$ms" -gt 500 ]; then
        id=$(printf '%s\n' "$rec" | field id)
        ev=$(printf '%s\n' "$rec" | field event)
        echo "  #$id $ev ($ms)"
    fi
done < "$data"

count_by=$(field event < "$data" | sort | uniq -c | sort -rn | head -1)
echo "most common event:${count_by% *}" | tr -s ' '

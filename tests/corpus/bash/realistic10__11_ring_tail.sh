#!/bin/bash
tail_n() {
    local n=$1 file=$2 i=0 count=0 line
    local -a ring=()
    while IFS= read -r line; do
        ring[i % n]=$line
        (( i++ ))
    done < "$file"
    count=$i
    local start=0
    if (( count > n )); then
        start=$(( count % n ))
    fi
    local taken=$(( count < n ? count : n ))
    for (( j = 0; j < taken; j++ )); do
        printf '%s\n' "${ring[(start + j) % n]}"
    done
    return $(( count > n ? 1 : 0 ))
}

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
for k in $(seq 1 12); do
    echo "line $k: $(( k * k ))"
done > "$tmp"

echo "--- last 4"
tail_n 4 "$tmp"
echo "status=$?"
echo "--- last 20"
tail_n 20 "$tmp"
echo "status=$?"

: > "$tmp"
echo "--- empty"
tail_n 3 "$tmp"
echo "status=$?"

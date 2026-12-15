#!/bin/bash
human() {
    local bytes=$1 unit=0 whole frac=0
    local -a units=(B KiB MiB GiB)
    whole=$bytes
    while (( whole >= 1024 && unit < ${#units[@]} - 1 )); do
        frac=$(( (whole % 1024) * 10 / 1024 ))
        whole=$(( whole / 1024 ))
        (( unit++ ))
    done
    if (( unit == 0 )); then
        printf '%d %s' "$whole" "${units[unit]}"
    else
        printf '%d.%d %s' "$whole" "$frac" "${units[unit]}"
    fi
}

data=$(cat <<'EOF'
assets.tar       1536000
logs             52428800
cache.db         987
build-output     3221225472
readme.txt       12
media            73400321
EOF
)

width=0
while read -r name _; do
    (( ${#name} > width )) && width=${#name}
done <<< "$data"

total=0
printf '%-*s  %12s  %s\n' "$width" "NAME" "SIZE" "HUMAN"
sorted=$(sort -k2,2 -n -r <<< "$data")
while read -r name bytes; do
    printf -v row '%-*s  %12d  %s' "$width" "$name" "$bytes" "$(human "$bytes")"
    echo "$row"
    total=$(( total + bytes ))
done <<< "$sorted"
printf '%s\n' "$(printf '%.0s-' $(seq 1 $((width + 30))))"
printf '%-*s  %12d  %s\n' "$width" "TOTAL" "$total" "$(human "$total")"
count=$(wc -l <<< "$data")
echo "files: ${count// /}"
big=()
while read -r name bytes; do
    if (( bytes > 100 * 1024 * 1024 )); then big+=("$name"); fi
done <<< "$data"
echo "over 100MiB: ${big[*]:-none}"

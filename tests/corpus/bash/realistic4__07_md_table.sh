#!/bin/bash
# Generate a Markdown table from pipe-separated rows, padding columns
rows=(
    "Tool|Language|Stars"
    "bash|C|95"
    "amber|Rust|1200"
    "shellcheck|Haskell|3"
)

declare -a widths
for row in "${rows[@]}"; do
    IFS='|' read -ra cells <<< "$row"
    i=0
    for c in "${cells[@]}"; do
        len=${#c}
        if [[ -z ${widths[i]} || $len -gt ${widths[i]} ]]; then
            widths[i]=$len
        fi
        i=$((i + 1))
    done
done

print_row() {
    local -a cells
    IFS='|' read -ra cells <<< "$1"
    local out="|" i w
    for i in "${!cells[@]}"; do
        w=${widths[i]}
        printf -v cell ' %-*s |' "$w" "${cells[i]}"
        out+=$cell
    done
    echo "$out"
}

print_row "${rows[0]}"
sep="|"
for w in "${widths[@]}"; do
    dashes=$(printf '%*s' "$((w + 2))" '' | tr ' ' '-')
    sep+="$dashes|"
done
echo "$sep"
for ((r = 1; r < ${#rows[@]}; r++)); do
    print_row "${rows[r]}"
done
echo "columns: ${#widths[@]}, widest stars cell: ${widths[2]}"

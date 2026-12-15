#!/bin/bash
# Validate a 9x9 sudoku grid: rows, columns and 3x3 boxes must hold 1-9 once each
grid=(
"534678912"
"672195348"
"198342567"
"859761423"
"426853791"
"713924856"
"961537284"
"287419635"
"345286179"
)

check_group() {
    local label=$1; shift
    local -A seen=()
    local d
    for d in "$@"; do
        if [[ $d == . || -z $d ]]; then
            echo "$label: empty cell"
            return 1
        fi
        if [[ -n ${seen[$d]} ]]; then
            echo "$label: duplicate $d"
            return 1
        fi
        seen[$d]=1
    done
    return 0
}

errors=0
for ((r = 0; r < 9; r++)); do
    check_group "row $((r + 1))" $(echo "${grid[r]}" | grep -o .) || errors=$((errors + 1))
done
for ((c = 0; c < 9; c++)); do
    col=()
    for ((r = 0; r < 9; r++)); do
        col+=("${grid[r]:c:1}")
    done
    check_group "col $((c + 1))" "${col[@]}" || errors=$((errors + 1))
done
for ((br = 0; br < 9; br += 3)); do
    for ((bc = 0; bc < 9; bc += 3)); do
        box=()
        for ((r = br; r < br + 3; r++)); do
            for ((c = bc; c < bc + 3; c++)); do
                box+=("${grid[r]:c:1}")
            done
        done
        check_group "box $((br / 3 * 3 + bc / 3 + 1))" "${box[@]}" || errors=$((errors + 1))
    done
done
echo "errors: $errors"
exit "$errors"

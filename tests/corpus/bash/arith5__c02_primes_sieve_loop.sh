#!/bin/bash
is_prime() {
    local n=$1 d=2
    (( n < 2 )) && return 1
    while (( d * d <= n )); do
        (( n % d == 0 )) && return 1
        ((d++))
    done
    return 0
}
found=()
for ((x = 1; x <= 30; x++)); do
    if is_prime $x; then
        found+=("$x")
    fi
done
echo "${found[*]}"
echo "count=${#found[@]} last=${found[-1]}"

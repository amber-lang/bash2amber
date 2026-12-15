#!/bin/bash
isqrt() {
    local n=$1
    if (( n < 2 )); then
        echo "$n"
        return
    fi
    local x=$n y=$(( (n + 1) / 2 ))
    while (( y < x )); do
        x=$y
        y=$(( (x + n / x) / 2 ))
    done
    echo "$x"
}
for n in 0 1 2 15 16 17 1000000 99999999; do
    printf 'isqrt(%d)=%d\n' "$n" "$(isqrt "$n")"
done

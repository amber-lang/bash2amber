#!/bin/bash
fact() {
    local n=$1 r=1 i
    for (( i = 2; i <= n; i++ )); do
        r=$(( r * i ))
    done
    printf '%s\n' "$r"
}
for n in 0 5 10 15 20 21; do
    printf '%2d! = %s\n' "$n" "$(fact $n)"
done

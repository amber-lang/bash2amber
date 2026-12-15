#!/bin/bash
add_one() {
    echo $(( $1 + 1 ))
}
scale() {
    local factor=$1; shift
    local out=()
    for v in "$@"; do
        out+=($(( v * factor )))
    done
    echo "${out[*]}"
}
add_one 41
scale 3 1 2 -4
echo "count args: $(( $# + 0 ))"

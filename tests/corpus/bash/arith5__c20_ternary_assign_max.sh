#!/bin/bash
max_of() {
    local m=$1; shift
    for v in "$@"; do
        (( v > m )) && m=$v
    done
    echo $m
}
max_of 3 9 -2 7
max_of -5 -9 -2
a=12; b=30
(( big = a > b ? a : b ))
echo "big=$big"
echo "min=$(( a < b ? a : b ))"

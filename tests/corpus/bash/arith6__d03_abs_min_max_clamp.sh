#!/bin/bash
abs() { local v=$1; (( v < 0 )) && v=$(( -v )); REPLY=$v; }
min() { (( $1 < $2 )) && REPLY=$1 || REPLY=$2; }
max() { if (( $1 > $2 )); then REPLY=$1; else REPLY=$2; fi; }
clamp() {
    local v=$1 lo=$2 hi=$3
    (( v < lo )) && v=$lo
    (( v > hi )) && v=$hi
    REPLY=$v
}
for v in -15 -1 0 7 42; do
    abs "$v"; a=$REPLY
    clamp "$v" 0 10; c=$REPLY
    min "$a" 20; m=$REPLY
    max "$c" 3; x=$REPLY
    echo "v=$v abs=$a clamp=$c min=$m max=$x"
done

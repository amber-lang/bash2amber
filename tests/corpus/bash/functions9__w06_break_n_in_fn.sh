#!/bin/bash
find_pair() {
    local i j
    for i in 1 2 3 4; do
        for j in 1 2 3 4; do
            if (( i * j == $1 )); then
                echo "found $i x $j"
                break 2
            fi
            if (( j > i )); then continue 2; fi
        done
    done
    echo "end"
}
find_pair 6
find_pair 12

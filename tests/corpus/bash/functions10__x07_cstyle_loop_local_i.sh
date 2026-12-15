#!/bin/bash
i=100
triangle() {
    local i n=$1 total=0
    for (( i=1; i<=n; i++ )); do
        total=$(( total + i ))
    done
    echo "$total"
}
triangle 4
echo "i after: $i"

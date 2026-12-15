#!/bin/bash
max_of() {
    local -i best=$1; shift
    for v in "$@"; do
        best=$(( v > best ? v : best ))
    done
    echo "$best"
}
echo "max=$(max_of 3 9 -2 7)"
echo "max=$(max_of -5 -9 -2)"
echo "max=$(max_of 0)"

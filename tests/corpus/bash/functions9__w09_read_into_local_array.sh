#!/bin/bash
split_csv() {
    local -a parts
    IFS=, read -ra parts <<< "$1"
    echo "n=${#parts[@]} second=${parts[1]}"
}
split_csv "x,y,z"
split_csv "one"

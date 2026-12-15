#!/bin/bash
reverse() {
    local s=$1 out="" i
    for (( i=${#s}-1; i>=0; i-- )); do
        out+=${s:i:1}
    done
    printf '%s\n' "$out"
}
capitalize() {
    local w=$1
    echo "${w^}"
}
reverse "hello"
capitalize "world"

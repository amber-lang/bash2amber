#!/bin/bash
reverse_num() {
    local n=$1 r=0
    while [ "$n" -gt 0 ]; do
        r=$(( r * 10 + n % 10 ))
        n=$(( n / 10 ))
    done
    echo "$r"
}
for v in 12345 1200 7 9081726354; do
    echo "$v -> $(reverse_num $v)"
done
s="4096"
rev=""
for ((i=${#s}-1; i>=0; i--)); do
    rev+=${s:i:1}
done
echo "string reverse: $rev"

#!/bin/bash
digit_sum() {
    local s=$1 total=0 i
    for ((i = 0; i < ${#s}; i++)); do
        total=$(( total + ${s:i:1} ))
    done
    echo $total
}
echo "$(digit_sum 98765)"
echo "$(digit_sum 0009)"
n=2025
until (( n < 10 )); do
    n=$(digit_sum $n)
done
echo "root=$n"

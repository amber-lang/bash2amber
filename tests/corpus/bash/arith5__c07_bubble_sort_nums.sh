#!/bin/bash
nums=(42 -3 17 8 0 17 -10)
n=${#nums[@]}
swaps=0
for ((i = 0; i < n - 1; i++)); do
    for ((j = 0; j < n - i - 1; j++)); do
        if (( nums[j] > nums[j+1] )); then
            tmp=${nums[j]}
            nums[j]=${nums[j+1]}
            nums[j+1]=$tmp
            ((swaps++))
        fi
    done
done
echo "sorted: ${nums[*]}"
echo "swaps: $swaps"

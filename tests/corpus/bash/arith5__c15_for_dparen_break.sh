#!/bin/bash
for ((;;)); do
    ((k++))
    for ((j = 0; ; j++)); do
        if (( j == 2 )); then break 2; fi
    done
done
echo "k=$k j=$j"
for ((i = 10; i > 0; i -= 3)); do
    printf '%d ' "$i"
done
echo

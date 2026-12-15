#!/bin/bash
limit() { echo 5; }
for ((i = 10; i > 0; i -= 3)); do
    for ((j = 0; j < $(limit); j++)); do
        if (( j * i > 12 )); then
            echo "break outer at i=$i j=$j"
            break 2
        fi
        (( j == 2 )) && continue
        echo "i=$i j=$j"
    done
done
echo "done i=$i"

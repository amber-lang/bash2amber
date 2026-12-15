#!/bin/bash
counts=(0 0 0)
for n in 1 2 3 4 5 6 7 8; do
    counts[$(( n % 3 ))]=$(( counts[n % 3] + n ))
done
echo "${counts[@]}"
declare -a hist
for n in 5 5 2 9 5; do
    (( hist[n]++ ))
done
echo "5 seen ${hist[5]} times, 2 seen ${hist[2]}"

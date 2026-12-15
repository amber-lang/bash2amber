#!/bin/bash
counts=(0 0 0 0)
for v in 1 3 3 0 2 3 1; do
    (( counts[v]++ ))
done
echo "${counts[@]}"
idx=2
(( counts[idx] += 10 ))
echo "${counts[idx]} ${counts[-1]}"
n=${#counts[@]}
(( n-- ))
echo "n=$n"

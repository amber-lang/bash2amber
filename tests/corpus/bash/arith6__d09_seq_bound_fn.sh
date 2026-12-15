#!/bin/bash
count_items() { echo 4; }
limit() { local n; n=$(count_items); echo $(( n * 2 - 1 )); }
for i in $(seq 1 "$(limit)"); do
    printf '%s ' "$i"
done
echo
total=0
for j in $(seq 10 -3 1); do
    total=$(( total + j ))
done
echo "total=$total"

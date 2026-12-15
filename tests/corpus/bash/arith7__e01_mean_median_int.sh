#!/bin/bash
data=(7 3 9 1 4 12 8)
sorted=($(printf '%s\n' "${data[@]}" | sort -n))
n=${#sorted[@]}
sum=0
for x in "${data[@]}"; do sum=$((sum + x)); done
echo "n=$n sum=$sum mean=$((sum / n)) rem=$((sum % n))"
if (( n % 2 )); then
  median=${sorted[n/2]}
else
  median=$(( (sorted[n/2-1] + sorted[n/2]) / 2 ))
fi
echo "median=$median"

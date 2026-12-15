#!/bin/bash
nums() { printf '%s\n' 5 12 9; }
total=0
max=0
while read -r n; do
  total=$((total + n))
  (( n > max )) && max=$n
done < <(nums)
echo "total=$total max=$max"
avg=$(( total / $(nums | wc -l) ))
echo "avg=$avg"

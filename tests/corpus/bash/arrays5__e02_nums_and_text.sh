#!/bin/bash
nums=(3 14 15 92 6)
names=(ann bob cy dee)
sum=0
for n in "${nums[@]}"; do
  sum=$((sum + n))
done
echo "sum=$sum"
echo "names: ${names[*]}"
echo "second name: ${names[1]}, third num: ${nums[2]}"
if (( nums[1] > nums[0] )); then echo "14 beats 3"; fi

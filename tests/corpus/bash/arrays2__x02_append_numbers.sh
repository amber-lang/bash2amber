#!/bin/bash
nums=()
i=1
while [ $i -le 5 ]; do
  nums+=($((i * i)))
  i=$((i + 1))
done
total=0
for n in "${nums[@]}"; do
  total=$((total + n))
done
echo "squares: ${nums[*]}"
echo "sum: $total"

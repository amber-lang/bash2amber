#!/bin/bash
nums=(12 7 -3 40 5)
total=0
for n in "${nums[@]}"; do
  total=$((total + n))
done
echo "sum=$total"
avg=$((total / ${#nums[@]}))
echo "avg=$avg"

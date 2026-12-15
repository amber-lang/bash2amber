#!/bin/bash
total=0; evens=0
for ((i = 0; i < 20; i += 3)); do
  total=$((total + i))
  if (( i % 2 == 0 )); then evens=$((evens + 1)); fi
done
echo "total=$total evens=$evens"
n=100
steps=0
while (( n > 1 )); do
  if (( n % 2 )); then n=$(( 3 * n + 1 )); else n=$(( n / 2 )); fi
  steps=$((steps + 1))
done
echo "steps=$steps"

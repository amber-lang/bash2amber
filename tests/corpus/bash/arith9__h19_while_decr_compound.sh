#!/bin/bash
n=20
steps=0
while (( n > 1 )); do
  if (( n % 2 == 0 )); then (( n /= 2 )); else (( n = n * 3 + 1 )); fi
  (( steps++ ))
done
echo "steps=$steps n=$n"

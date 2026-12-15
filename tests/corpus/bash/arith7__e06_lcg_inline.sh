#!/bin/bash
state=42
rolls=()
for ((i = 0; i < 10; i++)); do
  state=$(( (state * 6364136223 % 2147483647 + 1) ))
  rolls+=( $(( state % 6 + 1 )) )
done
echo "${rolls[*]}"
total=0
for r in "${rolls[@]}"; do total=$(( total + r )); done
echo "total=$total state=$state"

#!/bin/bash
lines=$(printf '%s\n' "x 1" "y 2" "z 3")
pairs=()
while read -r k v; do
  pairs+=("$k=$v")
done <<< "$lines"
for p in "${pairs[@]}"; do echo "$p"; done
declare -a nums=($(printf '%s\n' "${pairs[@]}" | cut -d= -f2))
echo "sum_len=${#nums[@]} first=${nums[0]}"

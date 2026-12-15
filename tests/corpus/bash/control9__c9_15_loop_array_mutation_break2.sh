#!/bin/bash
items=(a b c d)
for x in "${items[@]}"; do
  for y in "${items[@]}"; do
    if [[ $x == c && $y == b ]]; then break 2; fi
    printf '%s%s ' "$x" "$y"
  done
done
echo
echo "n=${#items[@]}"

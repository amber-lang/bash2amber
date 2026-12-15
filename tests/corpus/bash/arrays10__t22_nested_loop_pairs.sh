#!/bin/bash
left=(x y)
right=(1 2 3)
pairs=()
for l in "${left[@]}"; do
  for r in "${right[@]}"; do
    pairs+=("$l$r")
  done
done
echo "${#pairs[@]} pairs: ${pairs[*]}"

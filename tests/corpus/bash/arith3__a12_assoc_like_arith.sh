#!/bin/bash
declare -a grid
W=4
for r in 0 1; do
  for c in 0 1 2 3; do
    grid[r * W + c]=$(( r * 10 + c ))
  done
done
echo "${grid[5]} ${grid[7]}"
echo $(( grid[1 * W + 2] + 1 ))

#!/bin/bash
set -u
declare -A cell
R=2; C=3
for ((r = 0; r < R; r++)); do
  for ((c = 0; c < C; c++)); do
    cell["$r,$c"]=$((r * C + c))
  done
done
sum=0
for k in "${!cell[@]}"; do sum=$((sum + cell[$k])); done
echo "sum=$sum"
echo "mid=${cell[1,1]}"
echo "keys=${#cell[@]}"

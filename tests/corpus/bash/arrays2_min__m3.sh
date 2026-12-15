#!/bin/bash
grid=()
for ((c = 0; c < 3; c++)); do
  grid[c]=$c
done
echo "${#grid[@]}"

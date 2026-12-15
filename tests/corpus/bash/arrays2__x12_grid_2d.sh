#!/bin/bash
ROWS=3
COLS=4
grid=()
for ((r = 0; r < ROWS; r++)); do
  for ((c = 0; c < COLS; c++)); do
    grid[r * COLS + c]=$((r * 10 + c))
  done
done
for ((r = 0; r < ROWS; r++)); do
  line=""
  for ((c = 0; c < COLS; c++)); do
    line+="${grid[r * COLS + c]} "
  done
  echo "$line"
done
echo "elements: ${#grid[@]}"

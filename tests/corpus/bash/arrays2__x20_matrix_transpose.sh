#!/bin/bash
m=(1 2 3 4 5 6)
rows=2 cols=3
t=()
for ((r = 0; r < rows; r++)); do
  for ((c = 0; c < cols; c++)); do
    t[c * rows + r]=${m[r * cols + c]}
  done
done
for ((c = 0; c < cols; c++)); do
  row=()
  for ((r = 0; r < rows; r++)); do
    row+=("${t[c * rows + r]}")
  done
  echo "${row[*]}"
done

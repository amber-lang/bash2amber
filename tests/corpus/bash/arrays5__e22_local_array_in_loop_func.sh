#!/bin/bash
row_sum() {
  local -a row=("$@")
  local s=0 c
  for c in "${row[@]}"; do (( s += c )); done
  echo "$s"
}
grid=("1 2 3" "4 5 6" "7 8 9")
for line in "${grid[@]}"; do
  row_sum $line
done

#!/bin/bash
rows=("1 2 3" "4 5 6" "7 8 9")
for r in "${!rows[@]}"; do
  read -r -a cells <<< "${rows[r]}"
  echo "row $r: ${#cells[@]} cells, last=${cells[-1]}"
done
sums=()
for r in "${!rows[@]}"; do
  read -ra cells <<< "${rows[$r]}"
  s=0
  for c in "${cells[@]}"; do s=$((s + c)); done
  sums+=("$s")
done
echo "sums: ${sums[*]}"

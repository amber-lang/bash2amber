#!/bin/bash
rows=("1,2,3" "4,5" "")
for line in "${rows[@]}"; do
  local_row=()
  IFS=, read -ra cells <<< "$line"
  for c in "${cells[@]}"; do
    [[ -n $c ]] && local_row+=("$((c * 10))")
  done
  echo "row(${#local_row[@]}): ${local_row[*]:-none}"
done

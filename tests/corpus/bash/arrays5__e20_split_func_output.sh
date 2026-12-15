#!/bin/bash
get_ids() { echo "7 12 30"; }
ids=($(get_ids))
echo "n=${#ids[@]} max_index=$(( ${#ids[@]} - 1 ))"
i=0
while (( i < ${#ids[@]} )); do
  printf 'id[%d]=%s\n' "$i" "${ids[$i]}"
  ((i++))
done

#!/bin/bash
printf 'x 1\ny 22\nz 333\n' > nums.txt
sum_col() {
  local file=$1 col=$2 total=0 val
  while read -r -a f; do
    val=${f[col]}
    total=$(( total + ${#val} ))
  done < "$file"
  echo "$total"
}
sum_col nums.txt 1

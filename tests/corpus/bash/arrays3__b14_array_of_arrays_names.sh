#!/bin/bash
row0=(1 2 3)
row1=(4 5 6)
rows=(row0 row1)
for r in "${rows[@]}"; do
  declare -n ref=$r
  echo "$r: ${ref[*]} (${#ref[@]})"
done

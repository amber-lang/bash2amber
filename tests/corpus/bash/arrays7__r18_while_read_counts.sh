#!/bin/bash
declare -a counts
while IFS= read -r line; do
  ((counts[${#line}]++))
done <<'DATA'
abc
de

fghij
kl
DATA
for k in "${!counts[@]}"; do
  echo "$k: ${counts[k]}"
done

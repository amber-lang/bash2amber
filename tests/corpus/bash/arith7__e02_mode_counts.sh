#!/bin/bash
values="2 3 3 5 2 3 8 5"
declare -A count
for v in $values; do
  count[$v]=$(( ${count[$v]:-0} + 1 ))
done
best=0; mode=
for k in "${!count[@]}"; do
  c=${count[$k]}
  if (( c > best )); then best=$c; mode=$k; fi
done
echo "mode=$mode times=$best"

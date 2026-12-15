#!/bin/bash
vals=(5 3 9 1)
n=${#vals[@]}
for i in $(seq 0 $((n - 1))); do
  for j in $(seq $((i + 1)) $((n - 1))); do
    if [ "${vals[j]}" -lt "${vals[i]}" ]; then
      t=${vals[i]}; vals[i]=${vals[j]}; vals[j]=$t
    fi
  done
done
echo "${vals[*]}"

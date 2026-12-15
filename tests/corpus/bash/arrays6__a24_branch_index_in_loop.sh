#!/bin/bash
slots=(0 0 0 0)
k=0
for v in 5 6 7 8 9; do
  if (( v % 2 )); then
    k=$((k + 1))
    if (( k >= ${#slots[@]} )); then k=0; fi
  fi
  slots[k]=$((slots[k] + v))
done
echo "${slots[*]}"

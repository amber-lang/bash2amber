#!/bin/bash
set -u
items=(a b c)
idx=0
while [ "$idx" -lt "${#items[@]}" ]; do
  echo "item ${items[$idx]}"
  idx=$((idx+1))
done
printf '%s\n' "${items[@]:-none}"
x=${undefined_var:-fallback}
echo "x=$x"

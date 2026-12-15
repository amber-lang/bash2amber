#!/bin/bash
input=(b a c a b d c)
uniq_list=()
for item in "${input[@]}"; do
  seen=0
  for u in "${uniq_list[@]}"; do
    if [ "$u" = "$item" ]; then seen=1; break; fi
  done
  if [ $seen -eq 0 ]; then
    uniq_list+=("$item")
  fi
done
echo "${uniq_list[@]}"
echo "count=${#uniq_list[@]}"

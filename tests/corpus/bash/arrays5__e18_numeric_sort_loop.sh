#!/bin/bash
a=(42 7 19 3 88)
n=${#a[@]}
for ((i = 0; i < n; i++)); do
  for ((j = 0; j < n - i - 1; j++)); do
    if (( a[j] > a[j+1] )); then
      t=${a[j]}; a[j]=${a[j+1]}; a[j+1]=$t
    fi
  done
done
echo "${a[@]}"

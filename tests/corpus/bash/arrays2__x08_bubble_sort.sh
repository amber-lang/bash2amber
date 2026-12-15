#!/bin/bash
arr=(42 7 19 3 88 1)
n=${#arr[@]}
for ((i = 0; i < n - 1; i++)); do
  for ((j = 0; j < n - i - 1; j++)); do
    if (( arr[j] > arr[j+1] )); then
      tmp=${arr[j]}
      arr[j]=${arr[j+1]}
      arr[j+1]=$tmp
    fi
  done
done
echo "${arr[@]}"

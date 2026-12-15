#!/bin/bash
arr=(10 20 30 40)
i=1
echo "${arr[i+1]}"
echo "${arr[$((i*2))]}"
arr[i]=$((arr[i] + 5))
echo "${arr[1]}"
idx=0
while (( idx < ${#arr[@]} )); do
  echo "$idx:${arr[idx]}"
  ((idx++))
done

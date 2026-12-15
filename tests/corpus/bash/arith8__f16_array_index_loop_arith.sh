#!/bin/bash
arr=()
for ((i=0; i<4; i++)); do
  arr[i*2]=$((i*i))
done
echo "${!arr[@]}"
echo "${arr[@]}"
echo "${#arr[@]}"
let "last = ${#arr[@]} - 1"
echo "${arr[last]}"

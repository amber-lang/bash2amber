#!/bin/bash
arr=(a b c d e f)
unset 'arr[1]'
unset 'arr[3]'
echo "keys: ${!arr[*]} count=${#arr[@]}"
packed=()
for k in "${!arr[@]}"; do
  packed+=("${arr[k]}")
done
echo "packed: ${packed[*]} keys: ${!packed[*]}"
arr=("${packed[@]}")
echo "reset: ${arr[*]}"

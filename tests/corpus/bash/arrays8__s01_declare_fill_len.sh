#!/bin/bash
declare -a q
for w in alpha beta gamma; do
  q[${#q[@]}]="$w"
done
echo "count=${#q[@]}"
for ((i = 0; i < ${#q[@]}; i++)); do
  echo "$i:${q[i]}"
done

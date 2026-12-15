#!/bin/bash
arr=()
for x in apple banana cherry; do
  arr+=("$x")
done
arr+=("date")
echo "count: ${#arr[@]}"
for i in "${!arr[@]}"; do
  echo "$i: ${arr[$i]}"
done

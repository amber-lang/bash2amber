#!/bin/bash
arr=(1 2 3 4 5 6 7 8 9)
for round in 1 2; do
  new=()
  for x in "${arr[@]}"; do
    if (( x % 2 )); then
      new+=("$x")
    fi
  done
  arr=("${new[@]}")
  echo "round $round: ${arr[*]} (${#arr[@]})"
done

#!/bin/bash
find_pair() {
  local target=$1 i j
  for ((i = 1; i <= 5; i++)); do
    for ((j = i; j <= 5; j++)); do
      if (( i * j == target )); then
        echo "$i $j"
        return 0
      fi
    done
  done
  return 1
}
find_pair 12
find_pair 49 || echo "none"

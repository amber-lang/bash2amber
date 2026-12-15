#!/bin/bash
find_pair() {
  local target=$1 n
  for n in 1 2 3 4 5; do
    for m in 1 2 3 4 5; do
      [ $((n * m)) -eq "$target" ] || continue
      echo "$n x $m"
      return 0
    done
  done
  echo "none"
  return 3
}
find_pair 12
find_pair 7
echo "last=$?"

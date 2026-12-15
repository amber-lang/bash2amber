#!/bin/bash
declare -A memo
fib() {
  local n=$1
  if (( n < 2 )); then
    echo "$n"
    return
  fi
  if [[ -n ${memo[$n]} ]]; then
    echo "${memo[$n]}"
    return
  fi
  local a b
  a=$(fib $((n - 1)))
  b=$(fib $((n - 2)))
  memo[$n]=$((a + b))
  echo "${memo[$n]}"
}
fib 20
echo "cached: ${#memo[@]}"

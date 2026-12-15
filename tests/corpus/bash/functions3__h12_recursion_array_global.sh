#!/bin/bash
result=()
walk() {
  local depth=$1
  if (( depth == 0 )); then
    return
  fi
  result+=("d$depth")
  walk $((depth - 1))
  result+=("u$depth")
}
walk 3
echo "${result[*]}"
echo "n=${#result[@]}"

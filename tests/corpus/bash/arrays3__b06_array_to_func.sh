#!/bin/bash
sum_all() {
  local total=0 x
  for x in "$@"; do total=$((total + x)); done
  echo "$total"
}
nums=(4 8 15 16 23 42)
echo "sum=$(sum_all "${nums[@]}")"
echo "first3=$(sum_all "${nums[@]:0:3}")"

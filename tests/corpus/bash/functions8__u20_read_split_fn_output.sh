#!/bin/bash
fields() { echo "10 20 30"; }
sum_args() {
  local total=0 x
  for x in "$@"; do total=$((total + x)); done
  echo "$total"
}
read -ra parts <<< "$(fields)"
echo "n=${#parts[@]} first=${parts[0]}"
echo "sum=$(sum_args "${parts[@]}")"
total=$(sum_args ${parts[*]} 5)
echo "total=$total"

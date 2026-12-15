#!/bin/bash
minmax() {
  local min=$1 max=$1 v
  for v in "$@"; do
    (( v < min )) && min=$v
    (( v > max )) && max=$v
  done
  echo "$min $max"
}
read -r lo hi <<< "$(minmax 7 3 9 4)"
echo "lo=$lo hi=$hi"
read -r lo hi <<< "$(minmax 1)"
echo "lo=$lo hi=$hi"

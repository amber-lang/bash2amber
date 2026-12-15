#!/bin/bash
nums=(17 4 99 23)
max_of() {
  local m=$1 v
  shift
  for v; do
    (( v > m )) && m=$v
  done
  echo "$m"
}
biggest=$(max_of "${nums[@]}")
echo "max=$biggest"
echo "max of two: $(max_of 5 "${nums[1]}")"
echo "none: $(max_of 0)"

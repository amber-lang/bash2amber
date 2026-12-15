#!/bin/bash
fill() {
  items=()
  local n
  for n in "$@"; do
    items+=("item-$n")
  done
}
consume() {
  local i=0
  for x in "${items[@]}"; do
    echo "$i: $x"
    ((i++))
  done
}
fill 3 1 4
consume
echo "count=${#items[@]}"

#!/bin/bash
list() {
  local i
  for i in 3 1 2; do
    echo "item-$i"
  done
}
mapfile -t items < <(list)
echo "count=${#items[@]}"
sorted=$(printf '%s\n' "${items[@]}" | sort)
echo "$sorted"

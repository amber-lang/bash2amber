#!/bin/bash
make_list() {
  local i
  for ((i = 1; i <= $1; i++)); do
    echo "item$i"
  done
}
items=($(make_list 4))
echo "len ${#items[@]}"
echo "last ${items[-1]}"

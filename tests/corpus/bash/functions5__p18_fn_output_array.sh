#!/bin/bash
list_items() {
  echo "red"
  echo "green"
  echo "blue"
}
items=($(list_items))
echo "count=${#items[@]}"
echo "second=${items[1]}"
lines=()
while IFS= read -r l; do lines+=("$l:${#l}"); done < <(list_items)
printf '%s\n' "${lines[@]}"

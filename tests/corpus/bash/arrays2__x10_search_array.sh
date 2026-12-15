#!/bin/bash
fruits=(apple banana cherry date)
find_index() {
  local target=$1 i
  for i in "${!fruits[@]}"; do
    if [[ ${fruits[i]} == "$target" ]]; then
      echo "$i"
      return 0
    fi
  done
  return 1
}
for q in cherry kiwi; do
  if idx=$(find_index "$q"); then
    echo "$q found at $idx"
  else
    echo "$q not found"
  fi
done

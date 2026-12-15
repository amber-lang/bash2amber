#!/bin/bash
find_first() {
  local target=$1; shift
  for item in "$@"; do
    if [[ $item == "$target"* ]]; then
      echo "$item"
      return 0
    fi
  done
  return 1
}
find_first ban apple banana cherry
echo "rc=$?"
find_first zz apple banana
echo "rc=$?"

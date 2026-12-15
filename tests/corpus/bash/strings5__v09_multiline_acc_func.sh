#!/bin/bash
emit() {
  local prefix=$1; shift
  local item
  for item in "$@"; do
    printf '%s%s\n' "$prefix" "$item"
  done
}
out=$(emit "- " "one" "two words" '$three')
echo "$out"
count=$(echo "$out" | grep -c .)
echo "count=$count"

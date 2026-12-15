#!/bin/bash
evens=()
split() {
  evens=()
  local n odd=0
  for n in "$@"; do
    if (( n % 2 == 0 )); then evens+=("$n"); else ((odd++)); fi
  done
  return "$odd"
}
split 1 2 3 4 6
echo "odd count $?"
echo "evens: ${evens[*]}"

#!/bin/bash
evens() {
  local out=() x
  for x in "$@"; do
    (( x % 2 == 0 )) && out+=("$x")
  done
  printf '%s\n' "${out[@]}"
}
mapfile -t got < <(evens 1 2 3 4 5 6)
echo "got ${#got[@]}: ${got[*]}"

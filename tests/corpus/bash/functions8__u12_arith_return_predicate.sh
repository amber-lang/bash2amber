#!/bin/bash
bigger() {
  return $(( $1 > $2 ? 0 : 1 ))
}
max_of() {
  local best=$1 x
  shift
  for x in "$@"; do
    if bigger "$x" "$best"; then best=$x; fi
  done
  echo "$best"
}
m=$(max_of 3 9 4 7)
echo "max=$m"
if bigger 2 5; then echo "yes"; else echo "no $?"; fi

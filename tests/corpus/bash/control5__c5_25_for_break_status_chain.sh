#!/bin/bash
find_first() {
  local want=$1; shift
  local i=0
  for item in "$@"; do
    i=$((i+1))
    [ "$item" = "$want" ] && { echo "$i"; return 0; }
  done
  return 1
}
pos=$(find_first c a b c d) && echo "pos=$pos"
find_first z a b || echo "missing rc=$?"
if idx=$(find_first b a b); then echo "idx=$idx"; fi

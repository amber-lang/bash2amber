#!/bin/bash
join() {
  local sep=$1; shift
  local out="" first=1 x
  for x in "$@"; do
    if (( first )); then out=$x; first=0; else out+="$sep$x"; fi
  done
  printf '%s' "$out"
}
join ", " apple "big pear" cherry; echo
join "|" ; echo "[empty]"
join "" a b c; echo

#!/bin/bash
join() {
  local sep=$1; shift
  local out="" first=1 x
  for x in "$@"; do
    if (( first )); then out=$x; first=0; else out="$out$sep$x"; fi
  done
  printf '%s' "$out"
}
line=$(join ", " alpha beta "gamma delta")
echo "[$line]"
echo "[$(join - 1 2 3)]"

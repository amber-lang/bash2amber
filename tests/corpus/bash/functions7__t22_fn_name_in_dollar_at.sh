#!/bin/bash
join() {
  local sep=$1; shift
  local out="" first=1 x
  for x in "$@"; do
    if (( first )); then out=$x; first=0; else out+="$sep$x"; fi
  done
  printf '%s' "$out"
}
echo "$(join ', ' a 'b c' d)"
echo "$(join - $(join : 1 2 3) end)"

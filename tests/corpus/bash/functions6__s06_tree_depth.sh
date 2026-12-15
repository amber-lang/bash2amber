#!/bin/bash
declare -A kids
kids[root]="a b"
kids[a]="c"
kids[b]=""
kids[c]="d"
kids[d]=""
depth() {
  local node=$1 max=0 child d
  for child in ${kids[$node]}; do
    d=$(depth "$child")
    (( d > max )) && max=$d
  done
  return $(( max + 1 ))
}
depth root
echo "depth=$?"

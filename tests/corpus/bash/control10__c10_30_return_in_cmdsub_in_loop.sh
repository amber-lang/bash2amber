#!/bin/bash
pick() {
  local x
  for x in red green blue; do
    [[ $x == "$1" ]] && { echo "idx-$x"; return 0; }
  done
  echo "none"
  return 1
}
for c in green pink; do
  r=$(pick "$c") ; rc=$?
  echo "c=$c r=$r rc=$rc"
done

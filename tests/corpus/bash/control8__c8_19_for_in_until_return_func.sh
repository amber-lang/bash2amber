#!/bin/bash
search() {
  local target=$1 i=0
  until [ $i -ge 5 ]; do
    i=$((i+1))
    for w in red green blue; do
      if [ "$w" = "$target" ] && [ "$i" -eq 3 ]; then
        echo "found $w at $i"
        return 0
      fi
    done
  done
  echo "not found"
  return 2
}
search blue
search pink; echo "rc=$?"

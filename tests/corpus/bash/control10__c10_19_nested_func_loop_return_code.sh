#!/bin/bash
search() {
  local target=$1 row col
  for row in 1 2 3; do
    for col in a b c; do
      if [[ $row$col == "$target" ]]; then
        echo "at $row,$col"
        return 0
      fi
    done
  done
  return 9
}
search 2b; echo "rc=$?"
search 9z; echo "rc=$?"
if search 3c >/dev/null; then echo "3c found"; fi

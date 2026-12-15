#!/bin/bash
d=$(mktemp -d)
printf 'a 1\nb 2\n' > "$d/in"
sum_col2() {
  local total=0 k v
  while read -r k v; do total=$((total + v)); done < "$1"
  echo "$total"
}
echo "sum=$(sum_col2 "$d/in")"

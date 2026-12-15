#!/bin/bash
data=$(mktemp -d)/in.txt
printf 'apple 3\nbanana 5\ncherry 2\n' > "$data"
process() {
  local total=0 n
  while read -r name qty; do
    total=$((total + qty))
    echo "item=$name qty=$qty"
  done < "$1"
  echo "total=$total"
}
process "$data"

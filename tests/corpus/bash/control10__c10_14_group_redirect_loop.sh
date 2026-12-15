#!/bin/bash
d=$(mktemp -d)
{
  for i in 1 2 3; do
    echo "row $i"
    [ $i = 2 ] && continue
    echo "row $i end"
  done
} > "$d/out.txt"
while IFS= read -r l; do echo "got: $l"; done < "$d/out.txt"
rm -rf "$d"

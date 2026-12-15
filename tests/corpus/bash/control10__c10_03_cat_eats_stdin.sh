#!/bin/bash
f=$(mktemp); printf 'a\nb\nc\n' > "$f"
while read -r line; do
  echo "line=$line"
  read -r extra < "$f"
  echo "extra=$extra"
done < "$f"
rm -f "$f"

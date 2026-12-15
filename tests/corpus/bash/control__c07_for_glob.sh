#!/bin/bash
dir=$(mktemp -d)
cd "$dir" || exit 1
touch b.txt a.txt c.log
for f in *.txt; do
  echo "file: $f"
done
echo "count: $(ls *.txt | wc -l)"
cd / && rm -rf "$dir"

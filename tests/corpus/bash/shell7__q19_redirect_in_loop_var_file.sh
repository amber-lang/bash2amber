#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
for i in 1 2 3; do
  f="part_$i.txt"
  printf 'line %s\n' "$i" > "$f"
done
for f in part_*.txt; do
  read -r first < "$f"
  echo "$f -> $first"
done
cat part_1.txt part_3.txt > "merged.txt"
wc -l < merged.txt
cd /; rm -rf "$d"

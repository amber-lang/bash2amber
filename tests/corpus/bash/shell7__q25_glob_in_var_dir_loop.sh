#!/bin/bash
d=$(mktemp -d)
mkdir "$d/my docs"
printf 'a' > "$d/my docs/one.txt"
printf 'bb' > "$d/my docs/two.txt"
printf 'x' > "$d/my docs/skip.md"
dir="$d/my docs"
n=0
size=0
for f in "$dir"/*.txt; do
  n=$((n + 1))
  size=$((size + $(wc -c < "$f")))
  echo "file ${f##*/}"
done
echo "n=$n size=$size"
rm -rf "$d"

#!/bin/bash
shopt -s nullglob
d=$(mktemp -d); cd "$d" || exit 1
for f in *.md; do echo "md $f"; done
arr=(*.md)
echo "n=${#arr[@]}"
touch z.md y.md
arr=(*.md)
echo "n=${#arr[@]} first=${arr[0]}"

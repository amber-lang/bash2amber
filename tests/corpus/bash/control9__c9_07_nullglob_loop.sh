#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
shopt -s nullglob
touch b.txt a.txt
cnt=0
for f in *.txt *.md; do cnt=$((cnt+1)); echo "file $f"; done
echo "count $cnt"
shopt -u nullglob
for g in *.zip; do echo "lit $g"; done
rm -rf "$d"

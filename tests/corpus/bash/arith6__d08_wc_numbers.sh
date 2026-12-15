#!/bin/bash
f=$(mktemp)
for i in $(seq 1 12); do echo "line $i words here"; done > "$f"
lines=$(wc -l < "$f")
words=$(wc -w < "$f")
half=$(( lines / 2 ))
echo "lines=$lines words=$words half=$half"
if (( words > lines * 3 )); then echo "dense"; else echo "sparse"; fi
rm -f "$f"

#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
out="result.txt"
echo "first" > "$out"
echo "second" >> "$out"
cat "$out"
err=err.log
ls nosuchfile_zz 2> "$err"
echo "errlines=$(wc -l < "$err" | tr -d ' ')"
cd /; rm -rf "$d"

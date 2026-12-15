#!/bin/bash
d=$(mktemp -d)
printf 'apple\nbanana\napple\ncherry\nbanana\napple\n' > "$d/fruits.txt"
grep -v cherry "$d/fruits.txt" | sort | uniq -c | sed 's/^ *//'
rm -rf "$d"

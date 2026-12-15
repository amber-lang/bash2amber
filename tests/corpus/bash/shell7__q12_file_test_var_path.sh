#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
mkdir -p "sub dir"
printf 'x' > "sub dir/file one.txt"
dir="sub dir"
f="$dir/file one.txt"
if [ -d "$dir" ]; then echo "dir ok"; fi
if [ -f "$f" ]; then echo "file ok size=$(wc -c < "$f" | tr -d ' ')"; fi
[[ -e "$dir/missing" ]] || echo "missing absent"
[ -s "$f" ] && echo "non-empty"
cd /; rm -rf "$d"

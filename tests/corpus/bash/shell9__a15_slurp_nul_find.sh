#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
mkdir -p 'dir one'
printf 'x' > 'dir one/a file.txt'
printf 'y' > 'b.txt'
content=$(cat 'dir one/a file.txt'; cat b.txt)
echo "content=$content"
IFS= read -r -d '' all < b.txt; echo "all=[$all]"
find . -name '*.txt' -print0 | sort -z | while IFS= read -r -d '' f; do echo "f=[$f]"; done
cd /; rm -rf "$d"

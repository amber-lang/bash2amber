#!/bin/bash
d=$(mktemp -d)
printf 'b.txt\na file.txt\nc.txt\n' > "$d/list"
files=()
while read -r name; do
  files+=("$d/$name")
done < "$d/list"
for f in "${files[@]}"; do echo "${f##*/}"; done
rm -rf "$d"

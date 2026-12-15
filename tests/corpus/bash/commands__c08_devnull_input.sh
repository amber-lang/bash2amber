#!/bin/bash
d=$(mktemp -d)
printf 'b\na\nc\n' > "$d/in.txt"
sort < "$d/in.txt" > "$d/sorted.txt"
cat "$d/sorted.txt"
read -r first < "$d/in.txt"
echo "first=$first"
rm -rf "$d"

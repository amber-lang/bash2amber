#!/bin/bash
v="two words"
out=$(printf '%s\n' "$v" "c" | sort -r | tr '\n' ',')
echo "out=${out%,}"
up=$(printf '%s' "$v" | tr 'a-z' 'A-Z')
echo "[$up]"
joined="$(printf '%s-' 1 2 3)"
echo "${joined%-}"
if [ "$(printf 'ab' | wc -c | tr -d ' ')" -eq 2 ]; then echo "two bytes"; fi

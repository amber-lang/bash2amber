#!/bin/bash
tmp=$(mktemp -d)
printf '%s\n' 4 8 15 16 23 42 > "$tmp/nums.txt"
total=0
count=0
while IFS= read -r line; do
  total=$(( total + line ))
  count=$(( count + 1 ))
done < "$tmp/nums.txt"
echo "total=$total count=$count avg=$(( total / count ))"
rm -rf "$tmp"

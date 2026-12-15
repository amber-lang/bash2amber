#!/bin/bash
sum=0
count=0
printf '%s\n' 4 10 7 | while read -r v; do
  sum=$((sum + v))
  count=$((count + 1))
done
echo "sum=$sum count=$count"
d=$(mktemp -d); cd "$d" || exit 1
printf 'a 1\nb 22\nc 333\n' > data.txt
bytes=0
while read -r name size; do
  bytes=$((bytes + size))
  echo "$name:$size"
done < data.txt
echo "bytes=$bytes"
cd /; rm -rf "$d"

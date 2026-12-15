#!/bin/bash
count=0
printf 'a\nb\nc\n' | while read -r _; do
  count=$((count + 1))
done
echo "count=$count"
printf 'a\nb\nc\n' > src.txt
while read -r _; do count=$((count + 1)); done < src.txt
echo "count=$count"

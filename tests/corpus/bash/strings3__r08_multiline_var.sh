#!/bin/bash
text="line one
line two
line three"
echo "$text"
count=0
while IFS= read -r l; do
  count=$((count + 1))
  echo "$count: $l"
done <<< "$text"
echo "lines=$count"

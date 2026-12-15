#!/bin/bash
printf '%s\n' pear apple fig > words.txt
count=0
while read -r w; do
  count=$((count + 1))
  echo "$count:$w"
done < <(sort words.txt)
echo "total=$count"

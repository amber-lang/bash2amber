#!/bin/bash
printf '%s\n' alpha beta STOP gamma delta > words.txt
count=0
while IFS= read -r w; do
  count=$((count+1))
  if [ "$w" = STOP ]; then break; fi
  echo "word:$w"
done < words.txt
echo "count=$count last=$w"
while read -r w; do
  [ "$w" = beta ] && break
done < words.txt
echo "after second: $w"

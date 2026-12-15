#!/bin/bash
printf 'a\nb\nc\n' > words.txt
while read -r w; do
  if [ "$w" = b ]; then break; fi
done < words.txt
echo "last=$w"

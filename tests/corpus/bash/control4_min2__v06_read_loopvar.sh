#!/bin/bash
printf 'a\nb\nc\n' > words.txt
while read -r w; do
  :
done < words.txt
echo "last=$w"

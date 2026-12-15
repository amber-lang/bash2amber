#!/bin/bash
printf 'a\nb\nc\n' | while read -r w; do
  :
done
echo "last=${w:-none}"

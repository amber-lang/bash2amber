#!/bin/bash
i=0
while printf '%s\n' "$i" | grep -q '^[0-3]$'; do
  i=$((i+1))
  if [ "$i" -eq 2 ]; then echo "skip two"; continue; fi
  echo "i=$i"
done
echo "end i=$i"

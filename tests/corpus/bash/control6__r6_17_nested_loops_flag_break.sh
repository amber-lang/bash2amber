#!/bin/bash
found=0
for row in 1 2 3; do
  for col in a b c; do
    if [ "$row$col" = "2b" ]; then
      found=1
      break
    fi
    echo -n "$row$col "
  done
  [ "$found" -eq 1 ] && break
done
echo
echo "found=$found row=$row col=$col"

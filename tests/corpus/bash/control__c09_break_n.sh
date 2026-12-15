#!/bin/bash
for i in 1 2 3; do
  for j in a b c; do
    if [ "$j" = b ]; then continue 2; fi
    echo "$i$j"
  done
  echo "never $i"
done
for i in 1 2 3; do
  for j in x y; do
    echo "$i$j"
    if [ "$j" = y ] && [ "$i" = 2 ]; then break 2; fi
  done
done
echo end

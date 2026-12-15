#!/bin/bash
for i in 1 2 3; do
  for j in a b c; do
    if [ "$j" = b ]; then continue 2; fi
    echo "$i$j"
  done
  echo "not-reached $i"
done
for i in 1 2 3; do
  while true; do
    echo "w$i"; break 2
  done
  echo "after-while $i"
done
echo end

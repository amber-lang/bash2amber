#!/bin/bash
i=0
while true; do
  i=$((i+1))
  for k in x y; do
    [ "$i" -ge 2 ] && break 2
    echo "$i $k"
  done
done
echo "i=$i"

#!/bin/bash
i=0
until [ $i -ge 5 ]; do
  i=$((i+1))
  j=0
  while :; do
    j=$((j+1))
    [ $j -gt $i ] && break
    [ $((j % 2)) -eq 0 ] && continue
    printf '%d.%d ' $i $j
  done
  [ $i -eq 4 ] && break
done
echo
echo "i=$i"

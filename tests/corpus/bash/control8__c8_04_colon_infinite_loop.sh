#!/bin/bash
n=0
while :; do
  n=$((n + 1))
  [ $((n % 2)) -eq 0 ] && continue
  echo "odd $n"
  if [ "$n" -ge 7 ]; then break; fi
done
echo "final $n"

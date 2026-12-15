#!/bin/bash
for ((;;)); do
  k=0
  while :; do
    k=$((k+1))
    if ((k == 3)); then break; fi
  done
  echo "k=$k"
  ((k >= 3)) && break
done
echo "out"

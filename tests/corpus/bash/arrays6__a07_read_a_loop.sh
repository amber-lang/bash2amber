#!/bin/bash
data='1,2,3
4,5
6'
total=0
lines=0
while IFS=, read -r -a fields; do
  lines=$((lines + 1))
  echo "line $lines has ${#fields[@]} fields"
  for f in "${fields[@]}"; do
    total=$((total + f))
  done
done <<< "$data"
echo "total=$total lines=$lines"

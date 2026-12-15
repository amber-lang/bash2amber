#!/bin/bash
while IFS=, read -r name qty price; do
  total=$((qty * price))
  echo "$name: $total"
done <<< "apple,3,4
pear,10,2
kiwi,0,9"

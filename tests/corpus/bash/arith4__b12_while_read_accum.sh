#!/bin/bash
total=0
lines=0
while read -r name qty price; do
  total=$(( total + qty * price ))
  lines=$(( lines + 1 ))
  echo "$name: $(( qty * price ))"
done <<EOT
apple 3 10
pear 2 7
melon 1 25
EOT
echo "lines=$lines total=$total"

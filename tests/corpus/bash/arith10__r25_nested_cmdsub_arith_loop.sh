#!/bin/bash
total=0
for line in $(printf '%s\n' 4 5 6); do
  total=$(( total + $(echo $line | tr -d ' ') * 2 ))
done
echo "total=$total"

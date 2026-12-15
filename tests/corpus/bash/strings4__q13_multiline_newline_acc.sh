#!/bin/bash
acc=""
for w in red green blue; do
  acc+="$w"$'\n'
done
acc+=$'end\tmark\n'
printf '%s' "$acc"
echo "---"
echo "${#acc}"
lines=$(printf '%s' "$acc" | wc -l)
echo "lines=$lines"

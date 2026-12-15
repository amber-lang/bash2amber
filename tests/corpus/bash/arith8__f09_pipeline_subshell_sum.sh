#!/bin/bash
sum=0
printf '%s\n' 4 5 6 | while read -r n; do
  sum=$((sum + n))
done
echo "pipe sum=$sum"
count=0
for n in 4 5 6; do ((count+=n)); done
echo "loop count=$count"

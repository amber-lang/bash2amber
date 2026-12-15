#!/bin/bash
sum=0
while read -r n; do
  sum=$(( sum + n ))
done < <(echo "v1 10 x 20 y30" | tr ' ' '\n' | grep -E '^[0-9]+$')
echo "sum=$sum"
s=$(printf '%s' "abc123def45" | tr -cd '0-9')
echo "digits=$s len=${#s}"

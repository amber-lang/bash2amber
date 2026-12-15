#!/bin/bash
sum=0
for (( i = 1; ; i++ )); do
  sum=$(( sum + i * i ))
  if (( sum > 50 )); then
    break
  fi
done
echo "i=$i sum=$sum"
c=0
while true; do
  c=$((c + 3))
  [ "$c" -ge 12 ] && break
done
echo "c=$c"

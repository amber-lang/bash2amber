#!/bin/bash
n=5
while (( n-- > 0 )); do
  echo -n "$n "
done
echo
k=10
until (( k <= 7 )); do
  k=$(( k - 1 ))
  echo "k=$k"
done

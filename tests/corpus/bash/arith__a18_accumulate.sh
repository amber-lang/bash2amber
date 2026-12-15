#!/bin/bash
total=0
prod=1
evens=0
for n in 1 2 3 4 5 6; do
  total=$((total + n))
  prod=$((prod * n))
  if (( n % 2 == 0 )); then
    evens=$((evens + 1))
  fi
done
echo "total=$total prod=$prod evens=$evens"
i=0
while (( i < 4 )); do
  i=$((i + 1))
done
echo "i=$i"
until (( i == 0 )); do
  (( i-- ))
done
echo "i=$i"

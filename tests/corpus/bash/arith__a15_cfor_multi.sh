#!/bin/bash
for ((i = 0, j = 10; i < j; i++, j--)); do
  echo "$i $j"
done
sum=0
for ((k = 1; k <= 100; k += 7)); do
  sum=$((sum + k))
done
echo "sum=$sum"

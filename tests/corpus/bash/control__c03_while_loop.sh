#!/bin/bash
i=0
sum=0
while [ $i -lt 5 ]; do
  i=$((i + 1))
  sum=$((sum + i))
done
echo "i=$i sum=$sum"

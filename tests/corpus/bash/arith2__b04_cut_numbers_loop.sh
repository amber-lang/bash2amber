#!/bin/bash
data="10:20:30
4:5:6"
sum=0
while IFS=: read -r a b c; do
  sum=$(( sum + a + b + c ))
done <<< "$data"
echo "sum=$sum"
v=$(echo "7:8" | cut -d: -f2)
echo $(( v * v ))

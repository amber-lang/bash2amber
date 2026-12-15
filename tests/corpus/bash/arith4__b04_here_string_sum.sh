#!/bin/bash
sum=0
while read -r v; do
  sum=$((sum + v))
done <<< "10
20
30"
echo "sum=$sum"

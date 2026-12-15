#!/bin/bash
arr=(red green blue)
for ((i = 0; i < 3; i++)); do
  echo "a=${arr[$i]} b=${arr[i]} c=${arr[i+1]:-none}"
done

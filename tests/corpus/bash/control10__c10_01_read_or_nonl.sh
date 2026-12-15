#!/bin/bash
n=0
while IFS= read -r line || [[ -n $line ]]; do
  n=$((n+1)); echo "$n:$line"
done < <(printf 'alpha\nbeta\ngamma')
echo "total=$n"

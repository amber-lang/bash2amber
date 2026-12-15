#!/bin/bash
limit=30
declare -a composite
for (( i = 2; i <= limit; i++ )); do
  if [[ -z ${composite[i]} ]]; then
    printf '%d ' "$i"
    for (( j = i * i; j <= limit; j += i )); do
      composite[j]=1
    done
  fi
done
echo

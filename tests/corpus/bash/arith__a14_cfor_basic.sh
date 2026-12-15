#!/bin/bash
for ((i = 0; i < 5; i++)); do
  echo "i=$i"
done
for ((j = 10; j > 0; j -= 3)); do
  printf '%d ' "$j"
done
echo

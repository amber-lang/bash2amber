#!/bin/bash
for ((i = 5; i < 3; i++)); do
  echo "never $i"
done
echo "after empty"
for ((;;)); do
  break
done
n=0
for ((; n < 3; )); do
  n=$((n + 1))
done
echo "n=$n"

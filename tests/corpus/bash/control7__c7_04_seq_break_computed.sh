#!/bin/bash
sum=0
for i in $(seq 1 20); do
  sq=$((i * i))
  if (( sq > 50 )); then
    echo "break at i=$i sq=$sq"
    break
  fi
  sum=$((sum + sq))
done
echo "sum=$sum i=$i"

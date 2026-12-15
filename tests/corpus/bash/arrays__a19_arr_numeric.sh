#!/bin/bash
squares=()
for ((i = 1; i <= 6; i++)); do
  squares[i]=$((i * i))
done
sum=0
for s in "${squares[@]}"; do sum=$((sum + s)); done
echo "sum=$sum"
echo "elements=${#squares[@]} first=${squares[1]} idx=${!squares[*]}"

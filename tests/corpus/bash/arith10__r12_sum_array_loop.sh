#!/bin/bash
arr=(3 14 15 92 6)
sum=0
for v in "${arr[@]}"; do sum=$((sum + v)); done
echo "sum=$sum count=${#arr[@]} avg=$((sum / ${#arr[@]}))"

#!/bin/bash
n=0
until (( n >= 5 )); do
  printf '%d ' "$n"
  (( n++ ))
done
echo "end=$n"

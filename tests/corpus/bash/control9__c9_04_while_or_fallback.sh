#!/bin/bash
n=0
while [ "$n" -lt 3 ]; do
  n=$((n + 1))
  [ "$n" -eq 2 ] && continue
  echo "n=$n"
done || echo "never"
until [ "$n" -gt 5 ]; do n=$((n+2)); done && echo "reached $n" || echo "fail"

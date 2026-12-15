#!/bin/bash
lo=2
hi=$(( lo * 3 ))
for (( i = lo; i <= hi; i++ )); do
  printf '%d ' "$i"
done
echo
for (( j = hi * 2; j > lo; j -= 2 )); do
  printf '%d ' "$j"
done
echo

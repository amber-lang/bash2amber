#!/bin/bash
n=10
for ((k=0; k<n; k+=3)); do
  if [ "$k" -gt 3 ] && (( k < 9 )); then
    echo "mid $k"
  elif (( k >= 9 )); then
    echo "late $k"
  else
    echo "early $k"
  fi
done

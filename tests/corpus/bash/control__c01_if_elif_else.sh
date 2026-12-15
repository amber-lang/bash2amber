#!/bin/bash
for n in 1 5 10 -3; do
  if [ "$n" -lt 0 ]; then
    echo "$n negative"
  elif [ "$n" -eq 1 ]; then
    echo "$n one"
  elif [ "$n" -gt 5 ]; then
    echo "$n big"
  else
    echo "$n small"
  fi
done

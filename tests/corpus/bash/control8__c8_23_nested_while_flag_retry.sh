#!/bin/bash
attempts=0
outer=0
while [ "$outer" -lt 3 ]; do
  outer=$((outer+1))
  inner_ok=0
  j=0
  while [ "$j" -lt 3 ]; do
    j=$((j+1))
    attempts=$((attempts+1))
    if [ "$outer$j" = "23" ]; then inner_ok=1; break; fi
  done
  if [ "$inner_ok" -eq 1 ]; then
    echo "ok at $outer,$j"
    break
  fi
done
echo "attempts=$attempts"

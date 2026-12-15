#!/bin/bash
evens=(); odds=()
for n in 3 8 12 7 1 10; do
  if (( n % 2 )); then
    odds+=("$n")
  else
    evens+=("$n")
  fi
done
echo "evens=${evens[*]} (${#evens[@]})"
echo "odds=${odds[*]} (${#odds[@]})"

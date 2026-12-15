#!/bin/bash
for row in 1 2 3; do
  line=""
  for ((c=1; c<=row; c++)); do
    line+="*"
  done
  printf '%-5s|%03d\n' "$line" "$row"
done

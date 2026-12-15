#!/bin/bash
for i in 1 2 3 4 5 6 7 8; do
  if (( i % 2 == 0 )); then continue; fi
  if [ "$i" -eq 7 ]; then break; fi
  echo "odd $i"
done
echo "after: $i"

#!/bin/bash
for i in 1 2 3 4; do
  if [ "$i" -eq 3 ]; then echo "exiting at $i"; exit 7; fi
  echo "i=$i"
done
echo "unreachable"

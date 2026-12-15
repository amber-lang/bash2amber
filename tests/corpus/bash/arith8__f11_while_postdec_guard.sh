#!/bin/bash
n=4
while (( n-- > 0 )); do
  printf 'tick %d\n' "$n"
done
echo "final n=$n"
until (( n >= 3 )); do (( n += 1 )); done
echo "n=$n"

#!/bin/bash
for f in /nonexistent_a /etc/hostname_zz /nonexistent_b; do
  [ -e "$f" ] || { echo "no $f"; continue; }
  echo "has $f"
done
for n in 1 2 3; do
  test "$n" -ne 2 || continue
  echo "n=$n"
done

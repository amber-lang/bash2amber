#!/bin/bash
is_even() { (( $1 % 2 == 0 )); }
count=0
for n in 1 2 3 4 5 6; do
  if is_even "$n"; then
    count=$((count + 1))
  fi
done
echo "evens=$count"
while ! is_even "$count"; do
  count=$((count + 1))
done
echo "final=$count"

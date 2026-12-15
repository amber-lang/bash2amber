#!/bin/bash
n=0
bump() { n=$((n + 1)); echo "$n"; }
a=$(bump)
echo "a=$a n=$n"
bump >/dev/null
echo "n=$n"
for i in 1 2; do
  bump > /dev/null
done
echo "after loop n=$n"
{ bump; bump; } | cat
echo "after pipe n=$n"

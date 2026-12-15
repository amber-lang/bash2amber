#!/bin/bash
f() { echo $(( $1 * $1 )); }
echo $(( $(f 3) + 1 ))
echo $(( $(f 2) * $(f 4) ))
total=0
for n in 1 2 3; do
  total=$(( total + $(f $n) ))
done
echo "total=$total"

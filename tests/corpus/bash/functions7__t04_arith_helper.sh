#!/bin/bash
square() { echo $(( $1 * $1 )); }
offset=$(( $(square 3) + 1 ))
echo "offset=$offset"
total=0
for i in 1 2 3; do
  total=$(( total + $(square "$i") ))
done
echo "total=$total"

#!/bin/bash
double() { echo $(( $1 * 2 )); }
total=0
for n in 3 5 7; do
  r=$(double "$n")
  total=$((total + r))
done
echo "total=$total"

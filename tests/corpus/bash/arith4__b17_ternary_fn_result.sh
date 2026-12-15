#!/bin/bash
val() { echo $(( $1 % 3 )); }
for n in 4 5 6; do
  r=$(val $n)
  echo "$n -> $(( r == 0 ? 100 : r * 10 ))"
done

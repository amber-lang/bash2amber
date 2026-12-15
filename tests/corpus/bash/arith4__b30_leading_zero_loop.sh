#!/bin/bash
for n in 08 09 10; do
  echo "$n -> $(( 10#$n * 2 ))"
done
x=010
echo "$((x + 0))"

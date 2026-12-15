#!/bin/bash
for n in 3 15 9; do
  r=$(( n % 15 == 0 ? 0 : n % 3 == 0 ? 3 : n % 5 == 0 ? 5 : n ))
  echo "$n:$r"
done

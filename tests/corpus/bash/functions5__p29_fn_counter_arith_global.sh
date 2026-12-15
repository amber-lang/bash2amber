#!/bin/bash
declare -i hits=0
mark() { hits+=$1; }
for n in 2 5 1; do
  mark "$n"
  echo "hits=$hits"
done
mark $((hits * 2))
echo "final=$hits"

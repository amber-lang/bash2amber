#!/bin/bash
for pair in "10 2" "7 0" "9 -4"; do
  set -- $pair
  n=$1; d=$2
  if (( d != 0 )); then
    echo "$n/$d=$(( n / d )) r=$(( n % d ))"
  else
    echo "skip $n/0"
  fi
done

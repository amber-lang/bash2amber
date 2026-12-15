#!/bin/bash
for n in 08 09 010 0011; do
  echo "$(( 10#$n )) $(( 10#$n + 1 ))"
done
printf '%03d|%+d|% d\n' 7 5 3

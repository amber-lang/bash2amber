#!/bin/bash
sum=0
printf '%s\n' 5 10 | while read -r n; do
  sum=$(( sum + n ))
done
echo "sum in pipe=$sum"
total=0
for n in $(printf '%s\n' 5 10); do total=$(( total + n )); done
echo "total=$total"

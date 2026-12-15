#!/bin/bash
vals=(3 1 4 1 5)
sum=0
for i in ${!vals[*]}; do
  sum=$(( sum + vals[i] * (i + 1) ))
done
echo "weighted $sum"
(( vals[0] += 10 ))
echo "${vals[0]}"
(( vals[1]++ ))
echo "${vals[*]}"

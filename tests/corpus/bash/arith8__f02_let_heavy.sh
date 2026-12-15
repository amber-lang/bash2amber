#!/bin/bash
let i=0
let "sum = 0"
for w in 4 7 9; do
  let sum+=w
  let i++
done
let "prod = sum * i"
echo "$i $sum $prod"
let "sum -= 2" "sum *= 2"
echo "$sum"

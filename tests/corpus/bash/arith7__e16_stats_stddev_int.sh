#!/bin/bash
nums=(2 4 4 4 5 5 7 9)
n=${#nums[@]}
sum=0
for x in "${nums[@]}"; do (( sum += x )); done
mean=$(( sum / n ))
sq=0
for x in "${nums[@]}"; do
  d=$(( x - mean ))
  (( sq += d * d ))
done
var=$(( sq / n ))
sd=0
while (( (sd + 1) * (sd + 1) <= var )); do (( sd++ )); done
echo "mean=$mean var=$var sd~=$sd"

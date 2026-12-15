#!/bin/bash
counts=(0 0 0)
for i in 0 1 2 1 1; do
  counts[i]=$(( counts[i] + 1 ))
done
echo "${counts[@]}"
(( counts[0] += 10 ))
echo "${counts[0]}"
(( counts[2]++ ))
echo "${counts[2]}"

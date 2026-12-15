#!/bin/bash
words=(hi hello "wide word")
for i in 0 1 2; do
  echo "$i: ${#words[i]} ${#words[$i]}"
done
n=1
echo "via var: ${#words[n]}"
echo "arith: $(( ${#words[0]} + ${#words[1]} ))"

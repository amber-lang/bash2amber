#!/bin/bash
s="aaa:bbb:ccc"
n=0
while [[ $s == *:* ]]; do
  s=${s#*:}
  (( n++ ))
  echo "rest=$s n=$n"
done
if [[ -z $s ]]; then echo "empty"; else echo "left: $s"; fi
word="x"
for i in 1 2 3; do
  word+=$i
  if [[ $word == x12 ]]; then echo "match at $i"; fi
done
echo "final $word"

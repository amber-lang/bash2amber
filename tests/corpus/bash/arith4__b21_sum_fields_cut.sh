#!/bin/bash
data="x:3:7
y:4:1
z:10:2"
s=0
for line in $data; do
  IFS=: read -r _ a b <<< "$line"
  s=$(( s + a * b ))
done
echo "s=$s"

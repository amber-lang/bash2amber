#!/bin/bash
for w in a b; do
  printf -v tmp '<%s>' "$w"
  out+=$tmp
done
echo "$out"

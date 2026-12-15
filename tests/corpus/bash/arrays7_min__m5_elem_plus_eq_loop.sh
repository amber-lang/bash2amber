#!/bin/bash
b=(0 0)
for x in 1 2; do
  b[x-1]+=5
done
echo "${b[*]}"

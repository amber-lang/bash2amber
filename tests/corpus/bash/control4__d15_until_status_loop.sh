#!/bin/bash
i=0
until false; do
  i=$((i+1))
  [ $i -lt 3 ] && continue
  break
done
echo "until=$? i=$i"
until [ $i -eq 0 ]; do i=$((i-1)); done; echo "u2=$?"
while [ $i -lt 2 ]; do i=$((i+1)); false; done; echo "w=$?"

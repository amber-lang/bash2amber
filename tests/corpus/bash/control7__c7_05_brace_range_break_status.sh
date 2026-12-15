#!/bin/bash
found=
for k in {10..1}; do
  if [ $((100 % k)) -eq 0 ] && [ "$k" -lt 8 ]; then
    found=$k
    break
  fi
done
echo "found=$found k=$k"
[ -n "$found" ]
echo "status=$?"

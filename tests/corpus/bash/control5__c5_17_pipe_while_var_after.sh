#!/bin/bash
total=0
printf '3\n4\n5\n' | while read -r v; do
  total=$((total + v))
done
echo "piped total=$total"
found=none
while read -r v; do
  if [ "$v" -eq 4 ]; then found=$v; fi
done <<'IN'
3
4
5
IN
echo "found=$found"

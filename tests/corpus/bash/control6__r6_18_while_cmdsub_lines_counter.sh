#!/bin/bash
total=0
lines=$(printf '3\n5\nx\n7\n')
while IFS= read -r v; do
  if [[ $v =~ ^[0-9]+$ ]]; then
    total=$((total + v))
  elif [ "$v" = "x" ]; then
    echo "skip x"
    continue
  fi
done <<< "$lines"
echo "total=$total"

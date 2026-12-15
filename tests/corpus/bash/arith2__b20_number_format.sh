#!/bin/bash
for n in 5 42 1234567; do
  printf '%08d|%-6d|%+d\n' "$n" "$n" "$n"
done
x=7
printf -v padded '%03d' $(( x * 3 ))
echo "$padded"
echo "$(printf '%.2f' 3)"
w=$(( 1000000 / 3 ))
echo "$w"

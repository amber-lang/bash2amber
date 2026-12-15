#!/bin/bash
line=""
for i in 1 2 3; do
  pad=$(printf '%-*s' $((i*2)) "x")
  line="$line$pad|"
done
echo "$line"
printf -v row '%5.2s|' "hello"
echo "$row"

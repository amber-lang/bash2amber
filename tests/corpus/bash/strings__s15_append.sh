#!/bin/bash
s="a"
s+="b"
s+=" c"
echo "$s"
arr=()
out=""
for i in 1 2 3; do
  out+="$i,"
done
echo "$out"

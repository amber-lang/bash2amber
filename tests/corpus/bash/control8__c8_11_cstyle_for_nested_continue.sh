#!/bin/bash
out=""
for ((i=0; i<4; i++)); do
  for ((j=0; j<4; j++)); do
    (( j == i )) && continue
    (( i + j > 4 )) && break
    out+="$i$j "
  done
done
echo "$out"

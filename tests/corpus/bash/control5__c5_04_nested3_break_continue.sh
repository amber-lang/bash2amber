#!/bin/bash
out=""
for i in 1 2 3; do
  for j in 1 2 3; do
    for k in 1 2 3; do
      if [ $k -eq 2 ]; then continue 2; fi
      if [ $j -eq 3 ]; then break 2; fi
      out="$out$i$j$k "
    done
    out="$out| "
  done
  out="$out# "
done
echo "$out"

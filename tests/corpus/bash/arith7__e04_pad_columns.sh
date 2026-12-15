#!/bin/bash
width=8
for n in 5 42 -17 1024; do
  s=$n
  pad=$(( width - ${#s} ))
  line=""
  for (( i = 0; i < pad; i++ )); do line+=" "; done
  echo "[${line}${s}]"
done
zeros=$(printf '%06d' 37)
echo "zeros=$zeros"
echo "padded=$(printf '%-6s|' 37)"

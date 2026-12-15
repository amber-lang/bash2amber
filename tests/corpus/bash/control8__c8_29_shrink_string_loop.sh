#!/bin/bash
s="hello"
out=""
while [[ -n $s ]]; do
  out="${s: -1}$out"
  s=${s%?}
  [[ ${#s} -eq 2 ]] && { echo "half"; continue; }
done
echo "$out"

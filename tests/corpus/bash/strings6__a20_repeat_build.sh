#!/bin/bash
repeat() {
  local str=$1 n=$2 out=""
  while (( n-- > 0 )); do out+=$str; done
  echo "$out"
}
bar=$(repeat "=-" 5)
echo "$bar"
line=$(repeat "_" 0)
echo "[$line]"
box() {
  local w=$1 top
  top="+$(repeat - "$w")+"
  echo "$top"
  printf '|%-*s|\n' "$w" "hi"
  echo "$top"
}
box 6

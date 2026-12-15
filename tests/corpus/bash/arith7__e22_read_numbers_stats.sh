#!/bin/bash
min= max= total=0 count=0
while read -r v unit; do
  [[ -z $v ]] && continue
  if [[ -z $min ]] || (( v < min )); then min=$v; fi
  if [[ -z $max ]] || (( v > max )); then max=$v; fi
  total=$(( total + v ))
  count=$(( count + 1 ))
done <<'DATA'
15 kb
-3 kb

40 mb
8 kb
DATA
echo "count=$count min=$min max=$max total=$total avg=$(( total / count ))"

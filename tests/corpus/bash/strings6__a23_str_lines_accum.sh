#!/bin/bash
out=""
i=0
while (( i < 3 )); do
  printf -v line 'row %d\t[%s]' "$i" "${i//[0-9]/x}"
  out+="$line"$'\n'
  (( i++ ))
done
printf '%s' "$out" | cat -A
if [[ $out == *"row 1"* ]]; then echo found; fi

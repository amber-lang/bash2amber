#!/bin/bash
buf=""
for i in 1 2 3; do
  printf -v piece '%02d:%s;' "$i" "item$i"
  buf+=$piece
done
echo "$buf"
printf -v table '%-6s|%6s\n' name value
printf -v table2 '%s%s' "$table" "x-y"
printf '%s' "$table2"
echo
echo "len ${#table2}"

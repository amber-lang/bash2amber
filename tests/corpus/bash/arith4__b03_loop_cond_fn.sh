#!/bin/bash
ctr=$(mktemp)
echo 0 > "$ctr"
next() { local v; v=$(cat "$ctr"); echo $(( v + 1 )) > "$ctr"; echo "$v"; }
while (( $(next) < 4 )); do
  echo "iter"
done
echo "final $(cat "$ctr")"
rm -f "$ctr"

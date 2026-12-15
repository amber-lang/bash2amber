#!/bin/bash
f=$(mktemp); printf '1\n2\n3\n' > "$f"
exec 3< "$f"
sum=0
while read -u 3 v; do
  sum=$((sum + v))
  [ "$v" = 2 ] && continue
  echo "v=$v"
done
exec 3<&-
rm -f "$f"
echo "sum=$sum"

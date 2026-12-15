#!/bin/bash
t=$(mktemp)
printf 'alpha 1\nbeta 2\ngamma 3\n' > "$t"
total=0
last=""
while read -r name val; do
  total=$((total + val))
  last=$name
done < "$t"
echo "total=$total last=$last"
rm -f "$t"

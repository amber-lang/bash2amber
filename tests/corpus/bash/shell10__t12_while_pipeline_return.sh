#!/bin/bash
total=0
seq 1 4 | while read -r n; do
  [ "$n" -eq 3 ] && break
  total=$((total + n))
done
echo "total=$total"
printf 'b\na\n' | sort | { read -r first; echo "first=$first"; }

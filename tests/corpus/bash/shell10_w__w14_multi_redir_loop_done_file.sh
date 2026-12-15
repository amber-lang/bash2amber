#!/bin/bash
d=$(mktemp -d)
for n in 1 2 3; do
  echo "row $n"
  [ "$n" -eq 2 ] && echo "err $n" >&2
done > "$d/out" 2> "$d/err"
echo "out=$(wc -l < "$d/out") err=$(cat "$d/err")"

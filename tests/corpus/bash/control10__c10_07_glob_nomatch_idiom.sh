#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
touch b.log a.log
for f in *.log *.tmp; do
  [ -e "$f" ] || { echo "no match for $f"; continue; }
  echo "found $f"
done
for g in *.none; do
  [ -e "$g" ] || continue
  echo "unexpected $g"
done
echo "end"
cd / && rm -rf "$d"

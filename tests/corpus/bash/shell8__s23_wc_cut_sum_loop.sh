#!/bin/bash
total=0
for f in "$(printf 'a\nb\n')" "$(printf 'x\n')"; do
  n=$(printf '%s\n' "$f" | wc -l)
  total=$((total + n))
done
echo "total=$total"
printf '%s\n' 3 1 2 | sort -n | while IFS= read -r v; do printf '%d;' "$v"; done; echo

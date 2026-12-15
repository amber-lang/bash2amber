#!/bin/bash
d=$(mktemp -d)
cd "$d" || exit 1
touch "b file.txt" a.log c.txt
pats=('*.txt' '*.log' '*.none')
for p in "${pats[@]}"; do
  found=(${p})
  echo "$p -> ${#found[@]}: ${found[*]}"
done
for f in *.txt; do printf '<%s>\n' "$f"; done

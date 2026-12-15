#!/bin/bash
touch a1.txt b2.txt c3.log
pats=('*.txt' '*.log')
for p in "${pats[@]}"; do
  for f in $p; do echo "$p -> $f"; done
done
arr=(*.txt)
echo "n=${#arr[@]} ${arr[*]}"

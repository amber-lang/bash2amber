#!/bin/bash
pat="*.log"
names=("a.log" "b.txt" "*.log")
for n in "${names[@]}"; do
  if [[ $n == $pat ]]; then echo "glob: $n"; fi
  if [[ $n == "$pat" ]]; then echo "literal: $n"; fi
done

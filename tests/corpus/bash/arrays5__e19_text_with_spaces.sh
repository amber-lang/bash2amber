#!/bin/bash
titles=("war and peace" "dune" "the hobbit")
for t in "${titles[@]}"; do
  printf '%s\n' "$t"
done
echo "${#titles[0]} chars in first; ${#titles[@]} titles"
for t in ${titles[*]}; do echo "word: $t"; done | head -4

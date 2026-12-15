#!/bin/bash
text="the cat and the hat and the bat"
declare -A count
for w in $text; do
  ((count[$w]++))
done
for k in $(printf '%s\n' "${!count[@]}" | sort); do
  echo "$k=${count[$k]}"
done

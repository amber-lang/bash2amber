#!/bin/bash
declare -A count
words=(the cat the dog a cat the)
for w in "${words[@]}"; do
  (( count[$w]++ ))
done
for k in $(printf '%s\n' "${!count[@]}" | sort); do
  echo "$k=${count[$k]}"
done
echo "keys: ${#count[@]}"

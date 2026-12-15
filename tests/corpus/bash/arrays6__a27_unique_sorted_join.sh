#!/bin/bash
declare -A seen
words=()
for w in the cat the hat "a cat" cat; do
  [[ -n ${seen[$w]:-} ]] && continue
  seen[$w]=1
  words+=("$w")
done
IFS=+
echo "${words[*]}"
unset IFS
printf '%s|' "${words[@]}"; echo

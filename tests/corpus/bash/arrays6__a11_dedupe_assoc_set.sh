#!/bin/bash
input=(b a b c a d)
declare -A seen
unique=()
for x in "${input[@]}"; do
  if [[ -z ${seen[$x]} ]]; then
    seen[$x]=1
    unique+=("$x")
  fi
done
echo "unique: ${unique[*]}"
echo "distinct keys: ${#seen[@]}"

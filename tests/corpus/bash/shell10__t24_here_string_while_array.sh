#!/bin/bash
declare -a stack=()
while IFS= read -r item; do
  stack+=("$item")
done <<< "$(printf 'x\n y \n\nz')"
echo "n=${#stack[@]}"
printf '[%s]' "${stack[@]}"; echo

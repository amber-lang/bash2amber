#!/bin/bash
list=(keep drop keep drop keep)
out=()
for item in "${list[@]}"; do
  if [[ $item == drop ]]; then continue; fi
  out+=("$item")
done
list=("${out[@]}")
echo "left: ${#list[@]} -> ${list[*]}"

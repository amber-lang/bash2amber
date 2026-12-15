#!/bin/bash
names=(zero one "" three)
for i in "${!names[@]}"; do
  if [[ -z ${names[i]} ]]; then
    echo "hole at $i"
    continue
  fi
  echo "$i -> ${names[$i]}"
done
unset 'names[1]'
for i in "${!names[@]}"; do echo "left $i"; done

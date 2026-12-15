#!/bin/bash
all=(apple Banana cherry date Elder fig)
keep=()
for w in "${all[@]}"; do
  case $w in
    [a-z]*) keep+=("$w") ;;
  esac
done
echo "lower: ${keep[*]}"
echo "count: ${#keep[@]}"

#!/bin/bash
src=(one two three four)
for ((i = ${#src[@]} - 1; i >= 0; i--)); do
  printf '%s ' "${src[i]}"
done
echo
rev=()
for ((i = ${#src[@]} - 1; i >= 0; i--)); do rev[${#rev[@]}]=${src[i]}; done
echo "${rev[*]}"

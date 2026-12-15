#!/bin/bash
src=(a b c d)
rev=()
for ((i=${#src[@]}-1; i>=0; i--)); do
  rev+=("${src[i]}")
done
printf '%s\n' "${rev[@]}"

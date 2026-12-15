#!/bin/bash
declare -A score
score[zed]=3
score[amy]=10
score[bob]=7
for name in $(printf '%s\n' "${!score[@]}" | sort); do
  printf '%-5s %3d\n' "$name" "${score[$name]}"
done

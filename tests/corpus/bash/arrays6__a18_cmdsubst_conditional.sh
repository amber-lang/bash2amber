#!/bin/bash
lines=( $(printf '%s\n' keep1 skip keep2 | grep -v skip) )
out=()
for l in "${lines[@]}"; do
  if [[ $l == keep* ]]; then
    out+=("${l^^}")
  fi
done
echo "${out[@]}"
echo "${#out[@]}"

#!/bin/bash
declare -A score=([ann]=7 [bob]=3 [cy]=9)
total=0
for name in "${!score[@]}"; do
  total=$(( total + score[$name] ))
done
echo "total=$total"
best=""; bestv=-1
for name in $(printf '%s\n' "${!score[@]}" | sort); do
  if (( score[$name] > bestv )); then best=$name; bestv=${score[$name]}; fi
done
echo "best=$best ($bestv)"

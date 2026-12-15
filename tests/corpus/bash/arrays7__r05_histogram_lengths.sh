#!/bin/bash
counts=()
for w in a bb ccc dd e fff gggg bb; do
  counts[${#w}]=$(( ${counts[${#w}]:-0} + 1 ))
done
for i in "${!counts[@]}"; do
  echo "len $i -> ${counts[i]}"
done
declare -a hits
hits=()
for n in 2 2 5 2; do
  hits[n]=$(( ${hits[n]:-0} + 1 ))
done
echo "${hits[2]} ${hits[5]} total=${#hits[@]}"

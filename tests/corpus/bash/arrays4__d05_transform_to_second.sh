#!/bin/bash
src=(apple Banana cherry)
dst=()
for s in "${src[@]}"; do
  dst+=("${s^^}")
done
echo "${dst[@]}"
echo "${#dst[0]} ${#dst[2]}"

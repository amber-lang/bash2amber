#!/bin/bash
line="alpha,beta,,gamma"
IFS=',' read -ra parts <<< "$line"
echo "count=${#parts[@]}"
echo "last=${parts[-1]}"
for p in "${parts[@]}"; do
  printf '[%s]\n' "$p"
done

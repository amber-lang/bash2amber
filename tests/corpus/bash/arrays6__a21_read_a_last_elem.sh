#!/bin/bash
line="one two  three four"
read -r -a parts <<< "$line"
last=${parts[${#parts[@]}-1]}
echo "last=$last count=${#parts[@]}"
n=0
for p in "${parts[@]}"; do
  n=$((n + ${#p}))
done
echo "chars=$n"

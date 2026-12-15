#!/bin/bash
cat > data.txt <<'DATA'
alpha
beta

gamma
DATA
mapfile -t lines < data.txt
echo "n=${#lines[@]}"
for l in "${lines[@]}"; do
  echo "[$l]"
done

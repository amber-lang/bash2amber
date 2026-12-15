#!/bin/bash
keys=(host port user)
vals=(localhost 5432 admin)
declare -A conf
for i in "${!keys[@]}"; do
  conf[${keys[i]}]=${vals[i]}
done
for k in host port user; do
  echo "$k=${conf[$k]}"
done
echo "n=${#conf[@]}"

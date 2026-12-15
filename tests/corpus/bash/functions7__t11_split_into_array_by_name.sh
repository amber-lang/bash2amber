#!/bin/bash
split_csv() {
  local -n _out=$2
  IFS=, read -r -a _out <<< "$1"
}
split_csv "alpha,beta,,gamma" parts
echo "n=${#parts[@]}"
for p in "${parts[@]}"; do echo "[$p]"; done

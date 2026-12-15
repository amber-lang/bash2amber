#!/bin/bash
gen() {
  local -a out=()
  local n=$1 k
  for ((k = 1; k <= n; k++)); do out+=("row $k"); done
  printf '%s\n' "${out[@]}"
}
mapfile -t rows < <(gen 3)
echo "rows=${#rows[@]}"
echo "last=${rows[-1]}"

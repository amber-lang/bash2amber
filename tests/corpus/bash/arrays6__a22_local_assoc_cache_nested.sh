#!/bin/bash
declare -A calls
score() {
  local -A cache=()
  local k
  for k in "$@"; do
    if [[ -z ${cache[$k]} ]]; then
      cache[$k]=${#k}
      calls[$k]=$(( ${calls[$k]:-0} + 1 ))
    fi
  done
  echo "local keys: ${#cache[@]}"
}
score ab cde ab
score cde
echo "calls ab=${calls[ab]} cde=${calls[cde]}"

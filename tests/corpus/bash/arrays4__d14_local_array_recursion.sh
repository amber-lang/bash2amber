#!/bin/bash
flatten_sum() {
  local -a parts=("$@")
  local depth=$1
  if (( ${#parts[@]} == 0 )); then echo 0; return; fi
  local head=${parts[0]}
  parts=("${parts[@]:1}")
  echo $(( head + $(flatten_sum "${parts[@]}") ))
}
flatten_sum 1 2 3 4

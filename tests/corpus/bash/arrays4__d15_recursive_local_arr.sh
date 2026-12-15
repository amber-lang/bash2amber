#!/bin/bash
permute() {
  local prefix=$1
  shift
  local -a rest=("$@")
  if (( ${#rest[@]} == 0 )); then
    echo "$prefix"
    return
  fi
  local i
  for i in "${!rest[@]}"; do
    local -a next=("${rest[@]}")
    unset 'next[i]'
    permute "$prefix${rest[i]}" "${next[@]}"
  done
}
permute "" a b c

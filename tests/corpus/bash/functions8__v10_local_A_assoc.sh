#!/bin/bash
count_words() {
  local -A seen=()
  local w
  for w in "$@"; do
    seen[$w]=$(( ${seen[$w]:-0} + 1 ))
  done
  for w in "${!seen[@]}"; do
    echo "$w=${seen[$w]}" 
  done | sort
}
count_words a b a c a

#!/bin/bash
tally() {
  local -A seen=()
  local w
  for w in "$@"; do
    seen[$w]=$(( ${seen[$w]:-0} + 1 ))
  done
  for w in $(printf '%s\n' "${!seen[@]}" | sort); do
    echo "$w:${seen[$w]}"
  done
}
tally b a b c a b

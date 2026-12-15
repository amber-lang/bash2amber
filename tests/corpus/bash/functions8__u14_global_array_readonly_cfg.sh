#!/bin/bash
readonly -a EXCLUDES=(".git" "tmp" "build")
MAX_DEPTH=3

is_excluded() {
  local item=$1 e
  for e in "${EXCLUDES[@]}"; do
    [[ $item == "$e" ]] && return 0
  done
  return 1
}
walk() {
  local depth=$1 item
  shift
  for item in "$@"; do
    if is_excluded "$item"; then
      echo "skip $item"
    elif (( depth < MAX_DEPTH )); then
      echo "visit $item at $depth"
    fi
  done
}
walk 1 src .git build docs tmp
walk 3 x y

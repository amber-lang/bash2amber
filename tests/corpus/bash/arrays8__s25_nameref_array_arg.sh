#!/bin/bash
append_all() {
  local -n target=$1
  shift
  target+=("$@")
}
fill() {
  local -n dst=$1
  dst=(x y)
}
mine=(a)
append_all mine b "c d"
echo "${#mine[@]}: ${mine[*]}"
fill mine
echo "${mine[*]}"

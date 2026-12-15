#!/bin/bash
classify() {
  local v=$1
  if [ -z "$v" ]; then
    echo empty
  elif [ "$v" = "0" ]; then
    echo zero
  elif (( v < 0 )); then
    echo negative
  elif [[ $v == *[!0-9]* ]]; then
    echo notnum
  elif (( v % 2 == 0 )) && [ "$v" != "8" ]; then
    echo even
  else
    echo odd-or-eight
  fi
}
for x in "" 0 -3 abc 4 7 8; do
  printf '%s -> %s\n' "[$x]" "$(classify "$x")"
done

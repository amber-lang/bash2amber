#!/bin/bash
orig=(1 2 3)
modify() {
  local -a copy=("${orig[@]}")
  copy+=(4)
  copy[0]=99
  echo "inside: ${copy[*]}"
}
modify
echo "outside: ${orig[*]} (${#orig[@]})"

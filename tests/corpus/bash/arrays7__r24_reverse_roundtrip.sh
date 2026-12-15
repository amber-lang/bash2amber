#!/bin/bash
reverse() {
  local -a out=()
  local i
  for ((i = $# ; i >= 1; i--)); do
    out+=("${!i}")
  done
  printf '%s\n' "${out[@]}"
}
orig=(one two three)
IFS=$'\n' read -r -d '' -a rev < <(reverse "${orig[@]}")
echo "${rev[*]}"
echo "${rev[0]} ${#rev[@]}"

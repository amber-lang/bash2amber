#!/bin/bash
count_char() {
  local str="$1" ch="$2" n=0 i
  for ((i=0; i<${#str}; i++)); do
    [[ "${str:i:1}" == "$ch" ]] && n=$((n+1))
  done
  echo "$n"
}
count_char "banana" a
count_char "mississippi" s
count_char "" x

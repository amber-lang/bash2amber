#!/bin/bash
split_on() {
  local str=$1 delim=$2 item
  local -a out=()
  while [[ -n $str ]]; do
    if [[ $str == *"$delim"* ]]; then
      item=${str%%"$delim"*}
      str=${str#*"$delim"}
    else
      item=$str
      str=""
    fi
    out+=("$item")
  done
  printf '%s\n' "${out[@]}"
}
split_on "a->b->c" "->"
echo ---
split_on "x--" "--"

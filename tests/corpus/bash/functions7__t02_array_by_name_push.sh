#!/bin/bash
push() {
  local -n _arr=$1
  _arr+=("$2")
}
fruits=(apple)
push fruits banana
push fruits "cherry pie"
echo "${#fruits[@]}"
printf '<%s>\n' "${fruits[@]}"

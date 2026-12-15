#!/bin/bash
perms() {
  local prefix=$1 rest=$2
  if [ -z "$rest" ]; then
    echo "$prefix"
    return
  fi
  local i
  for ((i = 0; i < ${#rest}; i++)); do
    perms "$prefix${rest:i:1}" "${rest:0:i}${rest:i+1}"
  done
}
perms "" "abc" | paste -sd' '

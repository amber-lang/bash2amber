#!/bin/bash
permute() {
  local prefix=$1 rest=$2
  if [ -z "$rest" ]; then
    echo "$prefix"
    return
  fi
  local i c
  for (( i = 0; i < ${#rest}; i++ )); do
    c=${rest:i:1}
    permute "$prefix$c" "${rest:0:i}${rest:i+1}"
  done
}
permute "" abc

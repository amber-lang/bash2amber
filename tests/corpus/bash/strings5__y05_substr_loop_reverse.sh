#!/bin/bash
rev() {
  local s=$1 out="" i
  for ((i=${#s}-1; i>=0; i--)); do out+=${s:i:1}; done
  printf '%s' "$out"
}
rev "ab c\$d"; echo
r=$(rev "xyz"); echo "$r"

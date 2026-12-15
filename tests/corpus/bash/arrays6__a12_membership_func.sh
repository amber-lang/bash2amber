#!/bin/bash
contains() {
  local needle=$1 e
  shift
  for e; do
    [[ $e == "$needle" ]] && return 0
  done
  return 1
}
allowed=(read write "exec mode")
for want in write "exec mode" delete; do
  if contains "$want" "${allowed[@]}"; then
    echo "$want: allowed"
  else
    echo "$want: denied ($?)"
  fi
done

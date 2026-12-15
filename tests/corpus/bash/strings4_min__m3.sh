#!/bin/bash
f() {
  local -a parts
  IFS=":" read -ra parts <<< "$1"
  echo "${#parts[@]}"
}
f "a:b:c"

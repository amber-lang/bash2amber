#!/bin/bash
f() {
  local -a parts
  read -ra parts <<< "$1"
  echo "${#parts[@]}"
}
f "a b c"

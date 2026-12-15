#!/bin/bash
f() {
  local IFS="$1"
  echo "[$IFS]"
  local -a parts
  read -ra parts <<< "$2"
  echo "${#parts[@]}"
}
f ":" "a:b:c"

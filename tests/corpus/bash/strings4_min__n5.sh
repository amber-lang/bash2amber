#!/bin/bash
f() {
  local sep="$1"
  local IFS="$sep"
  read -ra parts <<< "$2"
  echo "${#parts[@]}"
}
f ":" "a:b:c"

#!/bin/bash
f() {
  local IFS=":"
  read -ra parts <<< "$1"
  echo "${#parts[@]}"
}
f "a:b:c"

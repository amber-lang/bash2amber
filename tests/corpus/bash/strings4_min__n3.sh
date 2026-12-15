#!/bin/bash
f() {
  local IFS=":"
  read -ra parts <<< "$2"
  echo "${#parts[@]}"
}
f x "a:b:c"

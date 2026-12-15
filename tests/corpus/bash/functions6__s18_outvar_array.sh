#!/bin/bash
split_into() {
  local IFS=,
  read -ra "$1" <<< "$2"
}
split_into parts "a,b,c"
echo "${#parts[@]} ${parts[1]}"

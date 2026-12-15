#!/bin/bash
show() {
  local -a list=("$@")
  local i
  for i in "${!list[@]}"; do
    echo "$i:${list[$i]}"
  done
}
show x "y z"
show

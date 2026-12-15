#!/bin/bash
build() {
  local -a items=("$@")
  local i
  for i in "${!items[@]}"; do
    echo "$i:${items[$i]}"
  done
  echo "count=${#items[@]}"
}
build apple "big pear" cherry

#!/bin/bash
split_on() {
  local IFS="$1"
  read -ra parts <<< "$2"
  echo "${#parts[@]}"
}
split_on ":" "a:b:c"
echo done

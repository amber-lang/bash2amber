#!/bin/bash
join() {
  local IFS=$1
  shift
  echo "$*"
}
parts=(a "b c" d)
join , "${parts[@]}"
join '' "${parts[@]}"
echo "${parts[*]}"

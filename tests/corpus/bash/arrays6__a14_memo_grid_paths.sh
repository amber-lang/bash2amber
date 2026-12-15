#!/bin/bash
declare -A cache
paths() {
  local r=$1 c=$2 key="$1,$2"
  if (( r == 0 || c == 0 )); then
    echo 1
    return
  fi
  if [[ ${cache[$key]+x} ]]; then
    echo "${cache[$key]}"
    return
  fi
  local up left
  up=$(paths $((r - 1)) "$c")
  left=$(paths "$r" $((c - 1)))
  cache[$key]=$((up + left))
  echo "${cache[$key]}"
}
echo "paths 3x3: $(paths 3 3)"
echo "entries: ${#cache[@]}"

#!/bin/bash
args=()
args+=(-n)
verbose=1
if [ "$verbose" -eq 1 ]; then
  args+=(-v)
fi
args+=("two words" "x")
printf '<%s>\n' "${args[@]}"
echo "count=${#args[@]}"
printf '%s ' "${args[@]:1:2}"; echo

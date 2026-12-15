#!/bin/bash
flatten() {
  local item
  local -a out=()
  for item in "$@"; do
    if [[ $item == \(* ]]; then
      echo "group"
    else
      out+=("$item")
    fi
  done
  printf '%s ' "${out[@]}"
  echo
}
range_list() {
  local n=$1
  if (( n == 0 )); then return 0; fi
  range_list $((n - 1))
  printf '%d\n' "$n"
}
flatten a '(b' c
range_list 3 | paste -sd+ -

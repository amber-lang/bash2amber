#!/bin/bash
map() {
  local fn=$1; shift
  local out=() x
  for x in "$@"; do out+=("$($fn "$x")"); done
  printf '%s\n' "${out[@]}"
}
double() { echo $(( $1 * 2 )); }
map double 1 2 3
wrap() { echo "<$1>"; }
map wrap alpha beta

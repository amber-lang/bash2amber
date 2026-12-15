#!/bin/bash
count_matches() {
  local pat=$1; shift
  local n=0 w
  for w in "$@"; do
    [[ $w == $pat ]] && n=$((n + 1))
  done
  return $n
}
count_matches "a*" apple avocado berry
echo "rc=$?"
count_matches "z*" apple
echo "rc=$?"

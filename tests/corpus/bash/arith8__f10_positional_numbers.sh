#!/bin/bash
calc() {
  local acc=0
  for v in "$@"; do
    acc=$(( acc + v ))
  done
  echo $acc
}
set -- 3 4 5
echo "sum=$(calc "$@")"
shift
echo "after shift: $(( $1 * $2 ))"
echo "rest: $(calc "$@")"
echo "count=$(( $# + 1 ))"

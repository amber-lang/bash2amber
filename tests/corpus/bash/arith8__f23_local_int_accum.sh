#!/bin/bash
tally() {
  local -i total=0 k
  for k in "$@"; do
    total+=k
    total+=$(( k * 10 ))
  done
  echo "$total"
}
t=$(tally 1 2 3)
echo "t=$t"
echo "k=${k-unset}"

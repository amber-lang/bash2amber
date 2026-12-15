#!/bin/bash
cleanup() { echo "cleanup ran with $?"; }
trap cleanup EXIT
work() {
  local i
  for i in 1 2 3; do
    if (( i == 2 )); then return 4; fi
    echo "step $i"
  done
}
work
echo "work returned $?"
exit 3

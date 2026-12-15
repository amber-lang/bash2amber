#!/bin/bash
sum_all() {
  local total=0
  while [ $# -gt 0 ]; do
    total=$((total + $1))
    shift
  done
  echo "$total"
}
x=$(sum_all 1 2 3 4)
echo "sum: $x"
echo "direct: $(sum_all 10 20)"

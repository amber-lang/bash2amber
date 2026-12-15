#!/bin/bash
classify() {
  local n=$1
  echo $(( n < 0 ? -1 : n == 0 ? 0 : n < 10 ? 1 : 2 ))
}
for v in -5 0 7 42; do
  echo "$v -> $(classify $v)"
done
x=3
echo $(( x > 2 ? (x > 5 ? 100 : 50) : 0 ))

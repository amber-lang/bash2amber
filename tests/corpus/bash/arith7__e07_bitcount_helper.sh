#!/bin/bash
popcount() {
  local x=$1 c=0
  while (( x != 0 )); do
    (( c += x & 1 ))
    (( x >>= 1 ))
  done
  echo "$c"
}
for v in 0 1 7 255 1023 4096; do
  echo "popcount($v)=$(popcount "$v")"
done

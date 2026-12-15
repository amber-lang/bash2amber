#!/bin/bash
pad() {
  local width=${2:-4} val=$1
  printf '%0*d\n' "$width" "$val"
}
pad 7
pad $((6 * 7))
pad $((2 ** 3)) 6
w=3
pad "$((w * 2))" "$((w + 1))"

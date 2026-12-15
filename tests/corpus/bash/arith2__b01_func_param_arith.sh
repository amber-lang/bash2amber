#!/bin/bash
add_scaled() {
  local a=$1 b=$2
  echo $(( a * 10 + b ))
}
add_scaled 3 4
x=$(add_scaled 5 6)
echo $(( x + 1 ))
echo "$(( $(add_scaled 1 2) + 1 ))"

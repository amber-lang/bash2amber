#!/bin/bash
width=4
show() {
  local x=$1
  cat <<EOF
x=$x
double=$((x * 2))
square=$((x ** 2 + width))
half=$(( x / 2 ))
EOF
}
show 7
show 10

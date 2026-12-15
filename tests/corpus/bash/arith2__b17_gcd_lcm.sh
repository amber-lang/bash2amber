#!/bin/bash
gcd() {
  local a=$1 b=$2 t
  while (( b != 0 )); do
    t=$(( b ))
    b=$(( a % b ))
    a=$t
  done
  echo $a
}
lcm() {
  local g
  g=$(gcd "$1" "$2")
  echo $(( $1 * $2 / g ))
}
echo "gcd=$(gcd 48 18)"
echo "lcm=$(lcm 4 6)"
echo $(( $(gcd 100 75) + 1 ))

#!/bin/bash
gcd() { local a=$1 b=$2 t; while (( b )); do t=$(( a % b )); a=$b; b=$t; done; echo "$a"; }
simplify() {
  local n=$1 d=$2 g
  g=$(gcd "$n" "$d")
  n=$(( n / g )); d=$(( d / g ))
  if (( d < 0 )); then n=$(( -n )); d=$(( -d )); fi
  echo "$n/$d"
}
simplify 84 -36
simplify 0 5
simplify 13 1
simplify -10 4

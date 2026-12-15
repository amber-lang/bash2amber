#!/bin/bash
is_even() { (( $1 % 2 == 0 )); }
classify() {
  if ! is_even "$1"; then echo "$1 odd"
  elif [ "$1" -gt 10 ]; then echo "$1 big-even"
  else echo "$1 small-even"; fi
}
for n in 3 8 12; do classify "$n"; done

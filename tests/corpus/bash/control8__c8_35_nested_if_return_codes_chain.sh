#!/bin/bash
classify() {
  if [ -z "$1" ]; then return 4
  elif [[ $1 == *[!0-9]* ]]; then return 5
  else
    if (( $1 > 100 )); then return 6; fi
    return 0
  fi
}
for v in "" 12 x9 500 42; do
  classify "$v"
  echo "[$v] -> $?"
done

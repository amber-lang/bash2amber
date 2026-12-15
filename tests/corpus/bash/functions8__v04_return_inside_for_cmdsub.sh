#!/bin/bash
first_even() {
  local n
  for n in $(seq 1 9); do
    if (( n % 2 == 0 )); then
      echo "$n"
      return 0
    fi
  done
  return 1
}
hit=$(first_even)
echo "hit=$hit"
first_even >/dev/null && echo "found"

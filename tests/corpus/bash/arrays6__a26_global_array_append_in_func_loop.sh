#!/bin/bash
results=()
collect() {
  local i
  for i in "$@"; do
    if (( i % 3 == 0 )); then
      results+=("fizz$i")
    fi
  done
}
collect 1 3 6
collect 9 10
for r in "${results[@]}"; do echo "$r"; done
echo "total ${#results[@]}"

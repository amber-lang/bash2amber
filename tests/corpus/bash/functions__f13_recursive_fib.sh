#!/bin/bash
fib() {
  local n=$1
  if (( n < 2 )); then
    echo "$n"
    return 0
  fi
  echo $(( $(fib $((n-1))) + $(fib $((n-2))) ))
}
for i in 0 1 2 3 7 10; do
  echo "fib($i)=$(fib $i)"
done

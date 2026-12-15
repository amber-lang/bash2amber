#!/bin/bash
fact() {
  local n=$1
  if (( n <= 1 )); then
    echo 1
    return
  fi
  local sub
  sub=$(fact $((n - 1)))
  echo $((n * sub))
}
echo "5! = $(fact 5)"
a=0; b=1
for ((i = 0; i < 10; i++)); do
  t=$((a + b)); a=$b; b=$t
done
echo "fib=$a"

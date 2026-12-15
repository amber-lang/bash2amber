#!/bin/bash
digit_sum() {
  local n=$1 s=0
  while (( n > 0 )); do
    s=$(( s + n % 10 ))
    n=$(( n / 10 ))
  done
  echo "$s"
}
echo "$(digit_sum 98765)"
echo "$(digit_sum 1000)"
num=4096
echo "sum of $num = $(digit_sum $num)"

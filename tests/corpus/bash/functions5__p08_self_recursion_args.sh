#!/bin/bash
sum_to() {
  local n=$1 acc=${2:-0}
  if [ "$n" -le 0 ]; then
    echo "$acc"
    return
  fi
  sum_to $((n - 1)) $((acc + n))
}
sum_to 5
sum_to 10
digits() {
  local n=$1 out=$2
  if (( n < 10 )); then
    echo "$n$out"
  else
    digits "$((n / 10))" "$((n % 10))$out"
  fi
}
digits 90817
digits 7

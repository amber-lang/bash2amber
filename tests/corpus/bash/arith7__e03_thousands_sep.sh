#!/bin/bash
commas() {
  local n=$1 out="" neg=""
  if (( n < 0 )); then neg="-"; n=$(( -n )); fi
  while (( n >= 1000 )); do
    out=$(printf ',%03d' $(( n % 1000 )))$out
    n=$(( n / 1000 ))
  done
  echo "$neg$n$out"
}
for v in 0 999 1000 12345 -987654 1234567890; do
  echo "$v -> $(commas "$v")"
done

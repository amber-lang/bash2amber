#!/bin/bash
sum() {
  local t=0
  for n; do t=$((t + n)); done
  echo "$t"
}
sum 1 2 3
sum

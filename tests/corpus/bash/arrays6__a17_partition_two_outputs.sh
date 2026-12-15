#!/bin/bash
pass=() fail=()
check() {
  if (( $1 >= 50 )); then pass+=("$2"); else fail+=("$2"); fi
}
check 70 alpha
check 20 beta
check 50 gamma
echo "pass: ${pass[*]}"
echo "fail: ${fail[*]}"
echo "counts: ${#pass[@]} ${#fail[@]}"

#!/bin/bash
set -euo pipefail
check_range() {
  local n=$1 lo=$2 hi=$3
  if [[ $n =~ ^-?[0-9]+$ ]] && [[ $n -ge $lo && $n -le $hi ]]; then
    echo "in: $n"
    return 0
  fi
  echo "out: $n"
  return 1
}
check_range 5 1 10
check_range 50 1 10 || echo "rejected 50"
check_range abc 1 10 || echo "rejected abc"
echo "done"

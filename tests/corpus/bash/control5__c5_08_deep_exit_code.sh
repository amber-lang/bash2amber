#!/bin/bash
check() {
  local v=$1
  if [ "$v" -gt 0 ]; then
    while true; do
      for x in a b; do
        if [ "$x" = b ] && [ "$v" -gt 1 ]; then
          echo "bailing at $x/$v"
          return 7
        fi
      done
      break
    done
  fi
  return 0
}
check 1; echo "rc1=$?"
check 2; echo "rc2=$?"
(check 3); echo "rc3=$?"
check 2 || exit 42
echo "not reached"

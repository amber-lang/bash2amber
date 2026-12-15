#!/bin/bash
first_num() {
  for arg; do
    local n=0
    while [ -n "$arg" ]; do
      case $arg in
        [0-9]*) echo "num $arg"; return 0 ;;
      esac
      arg=${arg#?}
      n=$((n+1))
      [ $n -gt 3 ] && break
    done
  done
  return 1
}
first_num ab 7x zz; echo "rc=$?"
first_num none; echo "rc=$?"

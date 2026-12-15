#!/bin/bash
check() {
  case $1 in
    ok) return 0 ;;
    warn) return 1 ;;
    *) return 127 ;;
  esac
}
for s in ok warn bogus; do
  check "$s"; rc=$?
  echo "$s -> $rc"
done

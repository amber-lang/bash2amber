#!/bin/bash
check() {
  [ "$1" -gt 0 ] || { echo "bad: $1" >&2; return 3; }
  echo "good: $1"
}
main() {
  local v
  for v in 4 0 9; do
    check "$v" || return $?
  done
  echo "all done"
}
main "$@"
exit $?

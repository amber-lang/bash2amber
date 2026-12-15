#!/bin/bash
check() {
  if [ "$1" -gt 5 ]; then
    echo "big"
    return 0
  fi
  echo "small"
  return 3
}
f() {
  local out
  out=$(check "$1")
  local rc=$?
  echo "out=$out rc=$rc"
  return $rc
}
f 2
f 9
echo "last=$?"

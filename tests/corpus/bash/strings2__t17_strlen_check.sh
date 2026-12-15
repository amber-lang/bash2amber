#!/bin/bash
check() {
  local s="$1"
  if [ -z "$s" ]; then
    echo "empty"
  elif [ ${#s} -gt 5 ]; then
    echo "long:${#s}"
  else
    echo "short:${#s}"
  fi
}
check ""
check "abc"
check "abcdefgh"
check "  "

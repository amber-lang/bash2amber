#!/bin/bash
find_first() {
  local want=$1 x
  for x in alpha beta gamma; do
    [ "$x" = "$want" ] && { echo "found:$x"; return 0; }
  done
  echo "missing:$want"
  return 4
}
find_first beta && echo "ok1"
find_first delta || echo "rc=$?"
find_first gamma | tr a-z A-Z

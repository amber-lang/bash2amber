#!/bin/bash
check() {
  local v=$1
  if [ "$v" = bad ]; then
    echo "bad value" >&2
    exit 4
  fi
  echo "ok $v"
}
check good
check bad
echo "not reached"

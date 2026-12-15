#!/bin/bash
check() {
  [ -n "$1" ] || return 3
  echo "ok $1"
}
check "x"
check ""
echo "status=$?"

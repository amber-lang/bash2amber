#!/bin/bash
die() {
  echo "fatal: $1" >&2
  exit "${2:-4}"
}
check_val() {
  [ "$1" -gt 0 ] || die "value $1 not positive" 7
  echo "ok $1"
}
check_val 3
check_val 0
echo "never"

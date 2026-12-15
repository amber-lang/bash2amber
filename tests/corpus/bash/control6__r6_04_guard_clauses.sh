#!/bin/bash
check_arg() {
  [ -z "$1" ] && { echo "empty"; return 1; }
  [ "${#1}" -gt 5 ] && return 2
  echo "ok: $1"
}
for v in "" abc toolongvalue; do
  check_arg "$v"
  rc=$?
  echo "rc=$rc"
done

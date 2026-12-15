#!/bin/bash
set -e
WORK=""
cleanup() {
  local rc=$?
  echo "cleanup rc=$rc" 
  [ -n "$WORK" ] && echo "work=$WORK" 
  return 0
}
trap cleanup EXIT
make_work() {
  WORK="scratch-dir"
  echo "making $WORK"
}
run() {
  make_work
  false_cmd() { return 1; }
  false_cmd
  echo "never"
}
run

#!/bin/bash
check() {
  grep -q "$2" <<< "$1"
}
wrapper() {
  check "$1" "$2"
  local rc=$?
  echo "checked rc=$rc"
  return $rc
}
wrapper "hello world" "world"; echo "a=$?"
wrapper "hello world" "xyz"; echo "b=$?"

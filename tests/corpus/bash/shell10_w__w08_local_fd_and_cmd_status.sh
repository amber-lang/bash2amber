#!/bin/bash
check_disk() {
  local out
  out=$(printf 'x\n' | grep -q y; echo $?)
  echo "$out"
}
check_disk

#!/bin/bash
main() {
  local cmd=$1
  shift
  local rest=("$@")
  echo "cmd=$cmd count=${#rest[@]}"
  for r in "${rest[@]}"; do echo " - $r"; done
}
main build "app one" two
main ping

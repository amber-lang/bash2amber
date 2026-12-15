#!/bin/bash
classify() {
  case "$1" in
    [0-9]*) echo "starts-digit" ;;
    *[[:upper:]]*) echo "has-upper" ;;
    "") echo "empty" ;;
    *\ *) echo "has-space" ;;
    *) echo "other:$1" ;;
  esac
}
for v in 9lives ABC "" "a b" plain; do classify "$v"; done

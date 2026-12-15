#!/bin/bash
classify() {
  case "$1" in
    [0-9]*) echo "digit" ;;&
    *[aA]*) echo "has-a" ;;&
    *) echo "other" ;;
  esac
}
classify 1a
classify xyz
classify A

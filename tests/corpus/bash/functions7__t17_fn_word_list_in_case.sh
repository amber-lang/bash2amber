#!/bin/bash
classify() {
  local w
  for w in "$@"; do
    case $w in
      [0-9]*) echo "num:$w" ;;
      -*) echo "flag:$w" ;;
      *) echo "word:$w" ;;
    esac
  done
}
classify 42 -v hello 7x

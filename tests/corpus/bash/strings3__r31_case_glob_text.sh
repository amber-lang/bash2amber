#!/bin/bash
f() {
  local s="$1"
  case "$s" in
    *.txt|*.md) echo "doc: $s" ;;
    [0-9]*) echo "num: $s" ;;
    "") echo "empty" ;;
    *) echo "other: $s" ;;
  esac
}
f "notes.md"
f "7up"
f ""
f "x y"

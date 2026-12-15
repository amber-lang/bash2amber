#!/bin/bash
find_key() {
  case "$1" in
    a) echo "alpha" ;;
    *) return 1 ;;
  esac
}
val=$(find_key z) || val="default"
echo "val=$val"
find_key a || echo "missing a"
find_key q || echo "missing q"

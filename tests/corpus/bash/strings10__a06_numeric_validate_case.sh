#!/bin/bash
check() {
  case "$1" in
    ''|*[!0-9]*) echo "'$1' not numeric" ;;
    *) echo "'$1' ok" ;;
  esac
}
check ""
check "123"
check "12a"
check "-5"

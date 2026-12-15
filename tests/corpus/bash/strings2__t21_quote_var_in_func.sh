#!/bin/bash
wrap() {
  local v="$1"
  printf '%s\n' "\"$v\""
  printf '%s\n' '\'"$v"'\'
  echo "'$v'"
}
wrap 'a b'
wrap 'x\y'

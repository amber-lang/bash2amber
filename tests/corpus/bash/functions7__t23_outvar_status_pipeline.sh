#!/bin/bash
parse_num() {
  local -n _res=$2
  if [[ $1 =~ ^[0-9]+$ ]]; then
    _res=$(( $1 * 10 ))
    return 0
  fi
  _res=-1
  return 1
}
parse_num 12 a && echo "a=$a"
parse_num x b || echo "b=$b"

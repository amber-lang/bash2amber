#!/bin/bash
parse() {
  case $1 in
    [0-9]*) echo "$(( $1 * 2 ))" ;;
    *) echo "bad input: $1" >&2; exit 5 ;;
  esac
}
v=$(parse 21); echo "v=$v"
w=$(parse x); echo "w=$w"
echo "not reached"

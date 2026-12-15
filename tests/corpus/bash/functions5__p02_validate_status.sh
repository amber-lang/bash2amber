#!/bin/bash
is_number() {
  case $1 in
    ''|*[!0-9]*) return 1 ;;
  esac
  return 0
}
is_in_range() {
  is_number "$1" || return 2
  [ "$1" -ge "$2" ] && [ "$1" -le "$3" ]
}
for v in 5 abc 42 -1 99; do
  if is_in_range "$v" 1 50; then
    echo "$v: in range"
  else
    echo "$v: rc=$?"
  fi
done

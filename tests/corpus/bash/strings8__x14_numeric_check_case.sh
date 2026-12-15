#!/bin/bash
is_int() {
  case $1 in
    ''|*[!0-9]*) return 1 ;;
    *) return 0 ;;
  esac
}
for v in 42 "" 4x -7 007; do
  if is_int "$v"; then echo "int: $v"; else echo "not: '$v'"; fi
done

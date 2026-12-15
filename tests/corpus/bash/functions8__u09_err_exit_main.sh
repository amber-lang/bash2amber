#!/bin/bash
err() { printf 'error: %s\n' "$*" >&2; }
die() { err "$@"; exit 3; }

parse() {
  local arg
  for arg in "$@"; do
    case $arg in
      --fail) return 4 ;;
      --die) die "fatal flag seen" ;;
      *) echo "arg=$arg" ;;
    esac
  done
}

main() {
  parse a b
  parse --fail
  echo "unreachable?"
}

main "$@"
echo "exit should not print"

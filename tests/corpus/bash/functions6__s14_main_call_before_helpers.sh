#!/bin/bash
main() {
  local x
  x=$(compute 6)
  show "$x"
}
compute() { echo $(( $1 * 7 )); }
show() { printf 'value=%s\n' "$1"; }
main "$@"

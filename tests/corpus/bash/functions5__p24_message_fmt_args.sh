#!/bin/bash
log() {
  local lvl=$1; shift
  printf '%s %s\n' "$lvl" "$*"
}
x="a b"
log INFO "x=$x" 'q"uote' "tab	here"
log WARN "pct 100% \$HOME"
log ERROR

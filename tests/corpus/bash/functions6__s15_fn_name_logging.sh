#!/bin/bash
log() {
  local level=$1; shift
  printf '[%s] %s\n' "$level" "$*"
}
step_one() { log INFO "starting"; log WARN "careful $1"; }
step_one 42
log DEBUG "done"

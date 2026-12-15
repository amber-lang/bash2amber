#!/bin/bash
info() { echo "info: $*"; }
warn() { echo "warn: $*" >&2; }
run_step() {
  local name=$1
  info "start $name"
  if [ "$name" = bad ]; then
    warn "step $name failed"
    return 1
  fi
  info "done $name"
}
run_step good
run_step bad 2>/dev/null; echo "rc=$?"
run_step bad 2>&1 | sed 's/^/> /'

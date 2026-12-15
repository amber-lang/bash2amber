#!/bin/bash
set -eu
log() { printf '%s\n' "$*" >> "$LOGFILE"; }
LOGFILE=$(mktemp)
run_step() {
  local name=$1; shift
  log "start $name"
  "$@" > /dev/null 2>&1 || { log "fail $name"; return 0; }
  log "ok $name"
}
run_step a true
run_step b false
run_step c ls /nonexistent_zz
sort "$LOGFILE" | uniq -c | sed 's/^ *//'
rm -f "$LOGFILE"

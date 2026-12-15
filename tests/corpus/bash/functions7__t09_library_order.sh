#!/bin/bash
main() {
  greet_all "$@"
  log "finished with ${#NAMES[@]} names"
}
greet_all() {
  NAMES=("$@")
  local n
  for n in "${NAMES[@]}"; do
    greet "$n"
  done
}
greet() { log "hello $(upper "$1")"; }
upper() { echo "${1^^}"; }
log() { echo "[log] $*"; }
main ann bob

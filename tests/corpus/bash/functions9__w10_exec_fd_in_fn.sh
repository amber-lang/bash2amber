#!/bin/bash
exec 3>&1
log() { echo "[log] $*" >&3; }
report() { log "start"; echo "plain $1"; log "end"; }
report 42 | cat
exec 3>&-

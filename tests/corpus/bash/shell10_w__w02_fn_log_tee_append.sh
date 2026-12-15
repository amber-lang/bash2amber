#!/bin/bash
d=$(mktemp -d); LOG="$d/app.log"
log() { echo "[app] $*" | tee -a "$LOG"; }
log start
log "second entry"
wc -l < "$LOG" | tr -d ' '

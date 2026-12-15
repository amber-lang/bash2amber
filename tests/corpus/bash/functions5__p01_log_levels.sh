#!/bin/bash
LOG_LEVEL=2
declare_levels() { :; }
log() {
  local lvl=$1; shift
  local num=0
  case $lvl in
    DEBUG) num=0 ;;
    INFO) num=1 ;;
    WARN) num=2 ;;
    ERROR) num=3 ;;
  esac
  if (( num >= LOG_LEVEL )); then
    printf '[%-5s] %s\n' "$lvl" "$*"
  fi
}
log DEBUG "hidden"
log INFO "also hidden"
log WARN "shown $LOG_LEVEL"
log ERROR "boom: $(echo nested)"
LOG_LEVEL=0
log DEBUG "now visible"

#!/bin/bash
log_err() { echo "ERROR: $*" >&2; }
check() {
  if [ "$1" -lt 0 ]; then
    log_err "negative: $1"
    echo "bad"
    return 1
  fi
  echo "good $1"
}
check 4
check -2
echo "rc=$?"

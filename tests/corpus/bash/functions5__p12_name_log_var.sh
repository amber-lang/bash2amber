#!/bin/bash
log=/dev/null
log() {
  echo "LOG: $*"
}
log "one"
echo "var log is $log"
log=5
log "two $log"
cnt=0
max() {
  local best=$1; shift
  for v; do
    if [ "$v" -gt "$best" ]; then best=$v; fi
  done
  echo "$best"
}
nums=(4 19 7)
echo "max=$(max "${nums[@]}")"
echo "max2=$(max 2 3)"

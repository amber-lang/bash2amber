#!/bin/bash
set -eu
process() {
  local item=$1
  while :; do
    if [ "$item" = retry ]; then
      echo "retrying"
      item=ok
      continue
    fi
    if [ "$item" = ok ]; then echo "ok done"; return 0; fi
    echo "unreachable"; return 9
  done
}
process retry
process ok
process bad || echo "bad rc=$?"

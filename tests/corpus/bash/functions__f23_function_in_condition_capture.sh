#!/bin/bash
get_mode() {
  if [ "$1" = "fast" ]; then echo "F"; return 0; fi
  echo "S"
  return 2
}
mode=`get_mode slow`
rc=$?
echo "mode=$mode rc=$rc"
while read -r l; do echo "read $l"; done <<< "$(get_mode fast)"

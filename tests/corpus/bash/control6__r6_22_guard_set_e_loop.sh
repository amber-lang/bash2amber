#!/bin/bash
set -e
process() {
  local f=$1
  [[ -n $f ]] || return 0
  echo "processing $f"
}
for item in a "" b; do
  process "$item"
done
count=0
(( count++ )) || true
echo "count=$count"

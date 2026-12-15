#!/bin/bash
RESULT=""
process() {
  local item
  for item in "$@"; do
    echo "processing $item..."
    RESULT+="[$item]"
  done
  echo "done"
}
process a b c
echo "result=$RESULT"

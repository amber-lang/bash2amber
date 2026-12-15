#!/bin/bash
next_id() {
  local id=${1:-0}
  id=$(( id + 1 ))
  echo "$id"
}
a=$(next_id)
b=$(next_id "$a")
c=$(next_id "$b")
echo "$a $b $c"

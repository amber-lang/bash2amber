#!/bin/bash
f() {
  local name="$1"
  echo "[$2]"
  echo "$name"
}
f "ann" "bob"

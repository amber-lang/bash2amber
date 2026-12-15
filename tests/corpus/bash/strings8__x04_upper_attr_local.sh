#!/bin/bash
f() {
  local -u up="$1"
  local -l low
  low="$1"
  printf '%s %s\n' "$up" "$low"
}
f "MixEd case"
f "abc-XYZ"

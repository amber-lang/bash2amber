#!/bin/bash
paths=(/usr /var)
scan() {
  local paths=()
  local p
  for p in "$@"; do paths+=("$p/x"); done
  echo "scan sees ${#paths[@]}: ${paths[*]}"
}
scan a b c
echo "global still: ${paths[*]}"

#!/bin/bash
gen() {
  local x
  for x in "$@"; do echo "$x"; done
}
mapfile -t got < <(gen a b)
echo "got ${#got[@]}: ${got[*]}"

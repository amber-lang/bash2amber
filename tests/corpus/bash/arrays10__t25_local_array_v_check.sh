#!/bin/bash
check() {
  local -a vals=("$@")
  if [[ -v vals[1] ]]; then echo "has second: ${vals[1]}"; else echo "no second"; fi
}
check a
check a b

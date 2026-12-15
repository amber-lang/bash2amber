#!/bin/bash
gen() {
  local out=()
  out+=(a)
  printf '%s\n' "${out[@]}"
}
mapfile -t got < <(gen)
echo "got ${#got[@]}"

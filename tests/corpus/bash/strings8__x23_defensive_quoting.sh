#!/bin/bash
set -u
greet() {
  local name="${1:-stranger}" greeting="${2:-Hello}"
  printf '%s, %s!\n' "$greeting" "$name"
}
greet
greet "Ann Lee" "Hi"
names=("x y" "z")
for n in "${names[@]}"; do greet "$n"; done
echo "${UNSET_VAR:-default}"

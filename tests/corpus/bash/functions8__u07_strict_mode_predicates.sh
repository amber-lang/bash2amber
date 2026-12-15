#!/bin/bash
set -euo pipefail

is_ready() {
  [[ -f "$1" ]]
}

check_all() {
  local f
  for f in "$@"; do
    if is_ready "$f"; then
      echo "ready"
    else
      echo "not ready"
    fi
  done
}

tmpf="$(mktemp)"
trap 'rm -f "$tmpf"' EXIT
check_all "$tmpf" /nonexistent/zzz
echo "done"

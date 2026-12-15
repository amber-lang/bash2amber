#!/bin/bash
check() {
  if [ "$1" -gt 5 ]; then
    echo "too big: $1" >&2
    exit 3
  fi
  echo "ok: $1"
}
check 2
check 9
echo "not reached"

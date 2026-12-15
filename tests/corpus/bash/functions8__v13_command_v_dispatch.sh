#!/bin/bash
hello() { echo "hello from fn"; }
run_if_exists() {
  if command -v "$1" >/dev/null 2>&1; then
    "$@"
  else
    echo "no $1"
    return 127
  fi
}
run_if_exists hello
run_if_exists nosuchthing_xyz
echo "rc=$?"

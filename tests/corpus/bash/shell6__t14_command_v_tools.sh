#!/bin/bash
for t in bash sed awk nosuchtool_zz; do
  if command -v "$t" >/dev/null 2>&1; then
    echo "$t: yes"
  else
    echo "$t: no"
  fi
done
have() { command -v "$1" > /dev/null; }
have awk && echo "awk ok"
have nosuchtool_zz || echo "fallback"
if ! command -v nosuchtool_zz > /dev/null 2>&1; then
  echo "missing tool"
fi

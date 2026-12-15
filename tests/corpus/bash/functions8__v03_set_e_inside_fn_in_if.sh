#!/bin/bash
set -e
check_inner() {
  set -e
  false
  echo "inner continued"
  return 0
}
if check_inner; then
  echo "if-branch taken"
fi
check_inner || echo "fallback"
echo "end"

#!/bin/bash
test() {
  echo "my test called with $# args: $1"
  return 0
}
test alpha
if [ 1 -eq 1 ]; then echo "builtin still works"; fi
test beta
echo "rc=$?"

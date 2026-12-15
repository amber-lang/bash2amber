#!/bin/bash
set -euo pipefail

probe() {
  echo "probe:$1"
  return "$2"
}

value="$(probe a 0)"
echo "value=$value"
rc=0
out="$(probe b 3)" || rc=$?
echo "out=$out rc=$rc"
if probe c 1 >/dev/null; then
  echo "unexpected"
else
  echo "c failed as expected"
fi
probe d 0
echo "after d"

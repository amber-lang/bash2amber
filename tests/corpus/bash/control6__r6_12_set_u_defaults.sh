#!/bin/bash
set -u
mode=${MODE:-fast}
level=${LEVEL:-}
echo "mode=$mode level=[$level]"
if [ -z "${EXTRA:-}" ]; then
  echo "no extra"
fi
count=${COUNT:-0}
for ((i = 0; i < count + 2; i++)); do
  echo "i=$i"
done
echo "${USERNAME-unset-ok}"

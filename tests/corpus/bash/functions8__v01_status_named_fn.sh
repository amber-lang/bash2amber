#!/bin/bash
status() {
  echo "status: $1"
  return "${2:-0}"
}
status ok
status bad 7
rc=$?
echo "rc=$rc"

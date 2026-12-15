#!/bin/bash
log=$(cat <<'LOG'
INFO start
WARN disk low
ERROR failed
LOG
)
if echo "$log" | grep -q ERROR; then
  echo "has error"
fi
if ! grep -q PANIC <<< "$log"; then
  echo "no panic"
fi
if grep -qi warn <<<"$log" && grep -q start <<<"$log"; then
  echo "warn and start"
fi

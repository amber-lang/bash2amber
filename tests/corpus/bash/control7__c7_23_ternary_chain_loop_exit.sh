#!/bin/bash
grade() {
  local s=$1
  [ "$s" -ge 90 ] && { echo A; return; }
  [ "$s" -ge 80 ] && { echo B; return; }
  [ "$s" -ge 70 ] || { echo F; return 1; }
  echo C
}
bad=0
for s in 95 85 72 40; do
  g=$(grade "$s") || bad=$((bad + 1))
  echo "$s -> $g"
done
exit "$bad"

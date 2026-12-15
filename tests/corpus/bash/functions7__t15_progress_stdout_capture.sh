#!/bin/bash
COUNT=0
count_lines() {
  local line
  while IFS= read -r line; do
    COUNT=$((COUNT + 1))
    echo "seen $COUNT"
  done
  echo "total $COUNT"
}
printf 'a\nb\n' | count_lines
out=$(printf 'x\ny\nz\n' | count_lines)
echo "captured: $out"
echo "global=$COUNT"

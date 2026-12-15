#!/bin/bash
raw=$'line one\r\nline two\r\n'
clean=$(printf '%s' "$raw" | tr -d '\r')
printf '%s\n' "$clean" | while read -r l; do
  echo "<$l>"
done
echo "${#clean}"

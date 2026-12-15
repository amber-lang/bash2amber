#!/bin/bash
emit() { printf '%s\n' "$@"; }
upcase() { tr '[:lower:]' '[:upper:]'; }
count=0
emit alpha beta | upcase | while read -r w; do
  count=$((count + 1))
  echo "$count:$w"
done
echo "count=$count"

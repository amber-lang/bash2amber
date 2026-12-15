#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
logf="run.log"
written=0
for w in alpha beta gamma; do
  echo "$w" | tee -a "$logf" > /dev/null
  written=$((written + 1))
done
echo "written=$written lines=$(wc -l < "$logf" | tr -d ' ')"
cat "$logf" | while IFS= read -r l; do printf '%s;' "${l^^}"; done; echo
cd /; rm -rf "$d"

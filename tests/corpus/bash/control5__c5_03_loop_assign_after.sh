#!/bin/bash
for it in "$@"; do
  last=$it
  count=$(( ${count:-0} + 1 ))
done
echo "count=${count:-0} last=${last:-none}"

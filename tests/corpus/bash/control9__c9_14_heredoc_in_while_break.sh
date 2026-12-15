#!/bin/bash
count=0
while read -r cmd; do
  count=$((count+1))
  case "$cmd" in
    stop) echo "stopping at $count"; break ;;
    *) echo "run: $cmd" ;;
  esac
done <<'LIST'
ls-like
ping
stop
never
LIST
echo "lines=$count"

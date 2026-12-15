#!/bin/bash
count=0
until [ "$count" -ge 100 ]; do
  read -r cmd || break
  count=$((count+1))
  case "$cmd" in
    skip) continue ;;
    quit) echo "quit at $count"; break ;;
  esac
  echo "cmd $count: $cmd"
done <<'IN'
go
skip
go
quit
never
IN
echo "count=$count"

#!/bin/bash
i=0
while read -r -t 1 line; do
  i=$((i+1)); echo "[$i] $line"
  [ "$line" = stop ] && break
done <<'IN'
go
stop
after
IN
echo "total=$i"

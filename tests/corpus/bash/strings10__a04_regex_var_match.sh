#!/bin/bash
re='^([a-z_]+)[[:space:]]*=[[:space:]]*(.*)$'
while IFS= read -r line; do
  if [[ $line =~ $re ]]; then
    echo "key=${BASH_REMATCH[1]} val=${BASH_REMATCH[2]}"
  else
    echo "skip: $line"
  fi
done <<'CONF'
name = demo
  bad line
path=/tmp/x y
CONF

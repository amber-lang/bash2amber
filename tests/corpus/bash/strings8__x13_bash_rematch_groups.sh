#!/bin/bash
for line in "key1=val_a" "bad line" "k2 = v2"; do
  if [[ $line =~ ^([a-z0-9]+)[[:space:]]*=[[:space:]]*(.*)$ ]]; then
    echo "k=${BASH_REMATCH[1]} v=${BASH_REMATCH[2]}"
  else
    echo "no match: $line"
  fi
done

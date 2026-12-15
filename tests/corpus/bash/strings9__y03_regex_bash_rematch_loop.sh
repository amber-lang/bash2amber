#!/bin/bash
re='^([a-z]+)=([0-9]+)$'
for line in "x=1" "yy=22" "bad"; do
  if [[ $line =~ $re ]]; then echo "${BASH_REMATCH[1]} -> ${BASH_REMATCH[2]}"; else echo "no: $line"; fi
done

#!/bin/bash
ticks=0
while :; do
  ticks=$((ticks+1))
  if [ "$ticks" -eq 2 ]; then
    flag=done
  fi
  if [ "${flag:-}" = done ]; then break; fi
done
echo "ticks=$ticks flag=$flag"

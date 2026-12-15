#!/bin/bash
tries=0
until ! [ "$tries" -lt 3 ]; do
  tries=$((tries+1))
  read -r reply <<EOR
attempt $tries
EOR
  echo "$reply"
done
if ! grep -q needle <<< "hay needle"; then echo "no"; else echo "found needle"; fi

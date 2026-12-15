#!/bin/bash
tries=0
while [ "$tries" -lt 3 ]; do
  tries=$((tries + 1))
  if [ "$tries" -eq 2 ]; then
    echo "retrying"
    continue
  fi
  echo "attempt $tries"
done
[ "$tries" -eq 3 ] && echo "three" || echo "not three"
echo "rc=$?"

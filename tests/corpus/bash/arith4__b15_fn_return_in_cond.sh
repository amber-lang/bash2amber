#!/bin/bash
sq() { local n=$1; echo $(( n * n )); }
for i in 1 2 3; do
  if [ "$(sq $i)" -gt 3 ]; then
    echo "$i squared is big: $(sq $i)"
  fi
done

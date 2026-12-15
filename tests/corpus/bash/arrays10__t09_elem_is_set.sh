#!/bin/bash
sparse=([0]=a [3]=d)
for i in 0 1 2 3; do
  if [[ -v sparse[$i] ]]; then
    echo "$i set: ${sparse[$i]}"
  else
    echo "$i unset"
  fi
done

#!/bin/bash
state=(ok fail ok)
for i in 0 1 2; do
  if [[ ${state[i]} == ok ]]; then
    echo "$i fine"
  elif [ "${state[$i]}" = fail ]; then
    echo "$i broken"
  fi
done
[[ -n ${state[5]} ]] || echo "index 5 empty"

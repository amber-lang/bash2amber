#!/bin/bash
steps=(1 4 9 16 25)
i=0
while (( i < ${#steps[@]} )); do
  if (( i + 1 < ${#steps[@]} )); then
    echo "${steps[i]}..${steps[i+1]}"
  else
    echo "last ${steps[i]}"
  fi
  (( i++ ))
done

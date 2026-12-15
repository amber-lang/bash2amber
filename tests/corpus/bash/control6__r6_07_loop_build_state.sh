#!/bin/bash
list=()
acc=""
for f in one two three four; do
  if [ "${#f}" -gt 3 ]; then
    list+=("$f")
    acc="$acc,$f"
  elif [ "$f" = "two" ]; then
    acc="${acc}[two]"
  fi
done
echo "n=${#list[@]} first=${list[0]} last=${list[-1]}"
echo "acc=$acc"
